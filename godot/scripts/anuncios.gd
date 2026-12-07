extends Node
## Ads, the Google Play way, and never in your face (the user, 6 Dec 2026: «Iremos mejor con el sistema gratis + anuncios»,
## «no quiero que sea invasivo», «150 y 500, ni para ti ni para mi. 0,99€ versión sin anuncios»):
##
## - an ad is only ever seen when you ask for it: "Ver un anuncio" on the pause page, worth REWARD euros, PER_DAY times a
##   day (the phone's own date, not the town's clock; per phone, not per saved game, so that switching games does not
##   give more);
## - the ad-free version, bought once in Google Play (PRODUCT, 0,99 €): the ads' line is gone and, the first time you
##   play each day, DAILY euros are yours.
##
## Only in the Google Play package: the feature "play" (tools/android_copia.py --play), whose copy of the project carries
## the two Android plugins in addons/ (AdMob, godot-sdk-integrations/godot-admob 7.0; Google Play Billing 3.3.0). On a PC,
## in the GitHub APK or without the plugins nothing here does anything and the pause page has no line of it. The plugins'
## own scripts are loaded by path, never named, so that a project without them still parses.
##
## The European consent (UMP) is asked for once, when the ads are set up at boot, if the phone is where it is needed;
## "Privacidad de los anuncios" on the pause page asks again.

const REWARD := 150
const PER_DAY := 3
const DAILY := 500
const PRODUCT := "sin_anuncios"                  # the in-app product's id in Play Console (one-time, 0,99 €)
## The AdMob ad unit of the rewarded ad. Empty: Google's test ads (and the test app id in the plugin's
## android_export.cfg) until the user's AdMob account has its own; the ids are not secret (every APK carries them).
const REWARDED_ID := ""
const ADMOB := "res://addons/AdmobPlugin/Admob.gd"
const BILLING := "res://addons/GodotGooglePlayBilling/BillingClient.gd"
const INAPP := 0                                 # (BillingClient.ProductType.INAPP)
const PURCHASED := 1                             # (BillingClient.PurchaseState.PURCHASED)

var G
var cfg_path := "user://anuncios.cfg"
var fake := false                                # self-test: no plugins, every ad "watched" at once
var day := ""                                    # the day `seen` counts
var seen := 0
var premium := false                             # the ad-free version is bought (kept, and asked of Play at each boot)
var daily_day := ""                              # the last day its DAILY euros were given
var price := ""                                  # the ad-free version's price as Play gives it ("0,99 €")
var ad_ready := false                               # a rewarded ad is loaded and can be shown
var consent_asked := false                       # the phone is where the consent form is needed (for the privacy line)
var _admob: Node
var _billing: Node
var _earned := false
var _retry := 0.0


func setup(game) -> void:
	G = game
	_load()
	if not on():
		return
	if fake:
		ad_ready = true
		return
	if ResourceLoader.exists(ADMOB):
		_admob = load(ADMOB).new()
		_admob.set("is_real", REWARDED_ID != "")
		_admob.set("android_real_rewarded_id", REWARDED_ID)
		_admob.set("max_rewarded_ad_cache", 1)
		add_child(_admob)
		for s in [["initialization_completed", _on_init], ["consent_info_updated", _on_consent_info],
				["consent_info_update_failed", _on_consent_failed], ["consent_form_loaded", _on_form_loaded],
				["consent_form_dismissed", _on_form_done], ["consent_form_failed_to_load", _on_form_done],
				["rewarded_ad_loaded", _on_loaded], ["rewarded_ad_failed_to_load", _on_load_failed],
				["rewarded_ad_user_earned_reward", _on_earned], ["rewarded_ad_dismissed_full_screen_content", _on_closed],
				["rewarded_ad_failed_to_show_full_screen_content", _on_show_failed]]:
			_admob.connect(s[0], s[1])
		_admob.call("initialize")
	if ResourceLoader.exists(BILLING):
		_billing = load(BILLING).new()
		add_child(_billing)
		_billing.connect("connected", _on_billing)
		_billing.connect("query_product_details_response", _on_details)
		_billing.connect("query_purchases_response", _on_purchases)
		_billing.connect("on_purchase_updated", _on_purchases)
		_billing.call("start_connection")


## the Google Play package with its plugins (or a self-test)
func on() -> bool:
	return fake or (OS.has_feature("play") and (Engine.has_singleton("AdmobPlugin") or Engine.has_singleton("GodotGooglePlayBilling")))


static func today() -> String:
	return Time.get_date_string_from_system()


func left() -> int:
	return PER_DAY - (seen if day == today() else 0)


## the pause page's lines: [text, Callable] each
func items() -> Array:
	var out := []
	if not on():
		return out
	if not premium:
		if left() > 0 and (_admob != null or fake):
			out.append([Loc.t("ad_watch") % [REWARD, left()], watch])
		if _billing != null or fake:
			out.append([Loc.t("ad_buy") % [price if price != "" else "0,99 €", DAILY], buy])
	if consent_asked and _admob != null:
		out.append([Loc.t("ad_privacy"), privacy])
	return out


func watch() -> void:
	if left() <= 0 or premium:
		return
	if fake:
		_earned = true
		_on_closed()
		return
	if not ad_ready or _admob == null:
		_toast(Loc.t("ad_none"))
		_load_ad()
		return
	_earned = false
	_admob.call("show_rewarded_ad")


func buy() -> void:
	if premium:
		return
	if fake:
		_got_premium()
		return
	if _billing == null:
		_toast(Loc.t("ad_buy_fail"))
		return
	var r = _billing.call("purchase", PRODUCT)
	if r is Dictionary and int(r.get("response_code", 0)) != 0:
		_toast(Loc.t("ad_buy_fail"))


func privacy() -> void:
	if _admob == null:
		return
	_admob.call("reset_consent_info")
	_admob.call("update_consent_info")


## the first game played each day in the ad-free version: DAILY euros (start_game)
func daily() -> void:
	if not premium or daily_day == today() or G == null or G.get("chavisca"):
		return
	daily_day = today()
	G.money += DAILY
	_save()
	_toast(Loc.t("ad_daily") % DAILY)


func _process(dt: float) -> void:
	if _retry > 0.0:
		_retry -= dt
		if _retry <= 0.0:
			_load_ad()


# --- AdMob ---------------------------------------------------------------------------------------------------------

func _on_init(_status = null) -> void:
	_admob.call("update_consent_info")


func _on_consent_info() -> void:
	var c = _admob.call("get_consent_status")
	var st: int = int(c.get("status")) if c != null else 0
	if st == 2 or st == 3:                       # (REQUIRED or OBTAINED: the phone is where consent is asked)
		consent_asked = true
	if st == 2 and _admob.call("is_consent_form_available"):
		_admob.call("load_consent_form")
	else:
		_load_ad()


func _on_consent_failed(_e = null) -> void:
	_load_ad()


func _on_form_loaded() -> void:
	_admob.call("show_consent_form")


func _on_form_done(_e = null) -> void:
	_load_ad()


func _load_ad() -> void:
	if _admob != null and not ad_ready and not premium:
		_admob.call("load_rewarded_ad")


func _on_loaded(_info = null, _resp = null) -> void:
	ad_ready = true


func _on_load_failed(_info = null, _err = null) -> void:
	ad_ready = false
	_retry = 60.0                                # (a minute, and again)


func _on_earned(_info = null, _reward = null) -> void:
	_earned = true


func _on_show_failed(_info = null, _err = null) -> void:
	ad_ready = false
	_toast(Loc.t("ad_none"))
	_load_ad()


func _on_closed(_info = null) -> void:
	if not fake:
		ad_ready = false
	if _earned and left() > 0:
		if day != today():
			day = today()
			seen = 0
		seen += 1
		_save()
		if G != null:
			G.money += REWARD
			_toast(Loc.t("ad_thanks") % REWARD)
	_earned = false
	if G != null and G.get("menu") != null and G.menu.visible and G.menu.page == "pause":
		G.menu.rebuild()
	if left() > 0:
		_load_ad()


# --- Google Play Billing -------------------------------------------------------------------------------------------

func _on_billing() -> void:
	_billing.call("query_product_details", PackedStringArray([PRODUCT]), INAPP)
	_billing.call("query_purchases", INAPP)


func _on_details(r: Dictionary) -> void:
	for d in r.get("product_details", []):
		if str(d.get("product_id", "")) == PRODUCT:
			var offers: Array = d.get("one_time_purchase_offer_details_list", [])
			if not offers.is_empty():
				price = str(offers[0].get("formatted_price", ""))


func _on_purchases(r: Dictionary) -> void:
	if int(r.get("response_code", -1)) != 0:
		return
	for p in r.get("purchases", []):
		if PRODUCT in Array(p.get("product_ids", [])) and int(p.get("purchase_state", 0)) == PURCHASED:
			if not bool(p.get("is_acknowledged", false)):
				_billing.call("acknowledge_purchase", str(p.get("purchase_token", "")))
			_got_premium()


func _got_premium() -> void:
	var first := not premium
	premium = true
	ad_ready = false
	_save()
	if first:
		_toast(Loc.t("ad_bought") % DAILY)
		if G != null and G.get("phase") == "play":
			daily()
		if G != null and G.get("menu") != null and G.menu.visible and G.menu.page == "pause":
			G.menu.rebuild()


# --- kept on the phone ---------------------------------------------------------------------------------------------

func _load() -> void:
	var c := ConfigFile.new()
	if c.load(cfg_path) != OK:
		return
	day = str(c.get_value("anuncios", "day", ""))
	seen = int(c.get_value("anuncios", "seen", 0))
	premium = bool(c.get_value("anuncios", "premium", false))
	daily_day = str(c.get_value("anuncios", "daily_day", ""))


func _save() -> void:
	var c := ConfigFile.new()
	c.set_value("anuncios", "day", day)
	c.set_value("anuncios", "seen", seen)
	c.set_value("anuncios", "premium", premium)
	c.set_value("anuncios", "daily_day", daily_day)
	c.save(cfg_path)


func _toast(text: String) -> void:
	if G != null and G.get("hud") != null:
		G.hud.toast(text, 3.0, G.menu != null and G.menu.visible)
