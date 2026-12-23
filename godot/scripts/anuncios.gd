extends Node
## Ads, the Google Play way, and never in your face (the user, 6 Dec 2026: «Iremos mejor con el sistema gratis + anuncios»,
## «no quiero que sea invasivo», «150 y 500, ni para ti ni para mi. 0,99€ versión sin anuncios»):
##
## - an ad is only ever seen when you ask for it, worth REWARD euros and PC_AD P.C., PER_DAY times a day (the phone's
##   own date, not the town's clock; per phone, not per saved game, so that switching games does not give more);
## - the ad-free version, bought once in Google Play (PRODUCT, 0,99 €), the «Vecino de honor»: no ads, and the first
##   time you play each day DAILY euros and PC_DAILY P.C. are yours, and a plaque of gold by your door (casa_fuera.gd).
## - Both behind one line of the pause page, «Premium», in gold with a gleam going over it and the ads left today on a
##   little disc, which opens a window of its own: a card with a picture for each, side by side, and the ads' privacy
##   small under them (the user, 8 Dec 2026: "añadiría una nueva opción, quizás con brillo animado [...] que ponga algo
##   así como "Premium" y ya dentro de esta todas las opciones de los anuncios, con ventana propia, imagenes coloridas";
##   of the proposal, «me gustan todas tus propuestas»). The pictures: tools/premium_dibujos.gd.
## - Never in the Modo Golismeo, where money is good for nothing («Los anuncios solo deberían salir en el modo historia o
##   multijugador»).
##
## Only on Android with the two plugins in addons/ (AdMob, godot-sdk-integrations/godot-admob 7.0; Google Play Billing
## 3.3.0), which tools/android_copia.py puts into its copies of the project: the Google Play package (the feature "play")
## and, since 0.4.3, the GitHub APK too (the user, 8 Dec 2026, «No me importa retrasar la release un poco»; the same
## package and key, so a purchase made in one is found by the other). On a PC or without the plugins nothing here does
## anything and the pause page has no line of it. The plugins' own scripts are loaded by path, never named, so that a
## project without them still parses.
##
## AdMob starts only on entering Premium, never during boot or ordinary play. Its web view
## runs in a process of its own, and on a phone short of memory, the game put away while it loaded, Android killed
## that process and Chromium the whole game with it (Optimización on the RMX5051, 13 Dec 2026, logs/home_z0_logcat.txt:
## «Render process ... kill (OOM or update) wasn't handed by all associated webviews, killing application»).
## The European consent (UMP) is asked for when opening Premium, if the phone is where it is needed;
## "Privacidad de los anuncios" in the Premium window asks again.

const REWARD := 150
const PER_DAY := 3
const DAILY := 500
## P.C. too (the user, 8 Dec 2026, asked for 3 an ad and 10 a day; told that a side mission is 3 and the neighbours'
## jobs 3 a day at most, and offered 1 and 3, «me gustan todas tus propuestas»)
const PC_AD := 1                  # for each ad watched
const PC_DAILY := 3               # each day in the ad-free version
const PIC_AD := "res://assets/premium/anuncio.png"
const PIC_HONOR := "res://assets/premium/honor.png"
const PRODUCT := "sin_anuncios"                  # the in-app product's id in Play Console (one-time, 0,99 €)
## The AdMob ad unit of the rewarded ad: the user's own since 8 Dec 2026 (empty would be Google's test ads); its app id
## is in the plugin's android_export.cfg. The ids are not secret (every APK carries them).
const REWARDED_ID := "ca-app-pub-6730042324498397/2132824720"
const ADMOB := "res://addons/AdmobPlugin/Admob.gd"
const BILLING := "res://addons/GodotGooglePlayBilling/BillingClient.gd"
const INAPP := 0                                 # (BillingClient.ProductType.INAPP)
const PURCHASED := 1                             # (BillingClient.PurchaseState.PURCHASED)

var G
var cfg_path := "user://anuncios.cfg"
var fake := false                                # self-test: no plugins, every ad "watched" at once
var day := ""                                    # the day `seen` counts
var seen := 0
signal honor_unlocked
var premium := false                             # the ad-free version is bought (kept, and asked of Play at each boot)
var daily_day := ""                              # the last day its DAILY euros were given
var price := ""                                  # the ad-free version's price as Play gives it ("0,99 €")
var ad_ready := false                               # a rewarded ad is loaded and can be shown
var consent_asked := false                       # the phone is where the consent form is needed (for the privacy line)
var started := false                             # Premium opened and AdMob initialization requested
var _consent_pending := false
var _loading := false
var _admob: Node
var _billing: Node
var _showing := false                            # an ad is on the screen: from watch() until it is closed
var _paid := false                               # ...and it has been paid, once, however often the plugin says so
var _retry := 0.0
var pick := 0                                    # the card picked in the Premium window
var _pics := {}


func setup(game) -> void:
	G = game
	_load()
	call_deferred("honor_plaque")              # (the world is built by then)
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
		# (not initialized here, while the town loads: start())
	if ResourceLoader.exists(BILLING):
		_billing = load(BILLING).new()
		add_child(_billing)
		_billing.connect("connected", _on_billing)
		_billing.connect("query_product_details_response", _on_details)
		_billing.connect("query_purchases_response", _on_purchases)
		_billing.connect("on_purchase_updated", _on_purchases)
		_billing.call("start_connection")


## A cached ad keeps a WebView alive. On the Realme a background renderer loss killed
## the whole game, even in Golismeo. Leave ads dormant until the player opens Premium.
## Billing still starts at boot to restore purchases and the daily reward.
func start() -> void:
	if started or _admob == null or golismeo() or premium:
		return
	started = true
	_consent_pending = true
	_log("start: Premium opened")
	_admob.call("initialize")


## an Android package with its plugins, Google Play's or GitHub's (or a self-test)
func on() -> bool:
	return fake or (OS.has_feature("android") and (Engine.has_singleton("AdmobPlugin") or Engine.has_singleton("GodotGooglePlayBilling")))


static func today() -> String:
	return Time.get_date_string_from_system()


func left() -> int:
	return PER_DAY - (seen if day == today() else 0)


## the pause page's line: «Premium», gleaming, with the ads left today on its disc ({} where there is none)
func pause_item() -> Dictionary:
	if not on() or golismeo():
		return {}
	var n := left() if not premium and (_admob != null or fake) else 0
	return {"text": Loc.t("ad_premium"), "do": _open, "shine": true, "badge": str(n) if n > 0 else ""}


func _open(honor := false) -> void:
	pick = 1 if honor and not premium else 0
	if G != null and G.has_method("_goto"):
		G._goto("premium")
		start()


func _pic(path: String) -> Texture2D:
	if not _pics.has(path):
		_pics[path] = preload("res://scripts/parts.gd").texture(path)
	return _pics[path]


## the Premium window (menu.gd's "duo"): the ad's card and the ad-free version's, or that one alone once it is yours
func cards() -> Array:
	var honor := {"tex": _pic(PIC_HONOR), "bg": Color("faeeda"), "gold": true, "btn_col": Color("b8860b"),
		"lines": [Loc.t("ad_honor_1"), Loc.t("ad_gold_van"), Loc.t("ad_manchega"), Loc.t("ad_honor_2") % [DAILY, PC_DAILY]]}
	if premium:
		honor["title"] = Loc.t("ad_honor_yes")
		honor["lines"].append(Loc.t("ad_today_got") if daily_day == today() else Loc.t("ad_today_next"))
		honor["lines"].append(Loc.t("ad_plaque"))
		honor["btn"] = Loc.t("ad_honor_thanks")
		honor["off"] = true
		return [honor]
	honor["title"] = Loc.t("ad_honor")
	honor["lines"].append(Loc.t("ad_honor_3"))
	honor["btn"] = Loc.t("ad_honor_btn") % (price if price != "" else "0,99 €")
	var n := left()
	var pips := []
	for k in range(PER_DAY):
		pips.append(k < n)
	var ad := {"tex": _pic(PIC_AD), "bg": Color("dceaf7"), "title": Loc.t("ad_card_title"),
		"lines": [Loc.t("ad_card_gain") % [REWARD, PC_AD]], "pips": pips,
		"pips_text": Loc.t("ad_card_left") % n if n > 0 else Loc.t("ad_card_none") % PER_DAY,
		"btn": Loc.t("ad_card_btn"), "off": n <= 0}
	return [ad, honor]


func page() -> Dictionary:
	var items := []
	var cs := cards()
	pick = clampi(pick, 0, cs.size() - 1)
	items.append({"duo": cs, "pick": pick, "pick_at": func(k): pick = clampi(k, 0, cs.size() - 1),
		"left": func(): pick = maxi(pick - 1, 0), "right": func(): pick = mini(pick + 1, cs.size() - 1), "do": _press})
	if consent_asked and (_admob != null or fake):
		items.append({"text": Loc.t("ad_privacy"), "do": privacy, "size": 20})
	items.append({"text": Loc.t("m_back"), "do": func(): G._goto("pause")})
	return {"title": Loc.t("ad_premium").to_upper(), "sub": Loc.t("ad_sub"), "items": items, "back": "pause",
		"foot": Loc.t("m_foot")}


## accept on the window's cards: the picked one's button
func _press() -> void:
	if premium:
		return
	if pick == 0:
		watch()
	else:
		buy()


## no ads in the Modo Golismeo: its money is good for nothing there (the user, 8 Dec 2026: «Los anuncios solo deberían
## salir en el modo historia o multijugador»)
func golismeo() -> bool:
	return G != null and bool(G.get("chavisca"))


func watch() -> void:
	if left() <= 0 or premium or golismeo() or _showing:
		return
	if fake:
		_showing = true
		_paid = false
		_on_earned()
		_on_closed()
		return
	if not ad_ready or _admob == null:
		_log("watch: none loaded yet")
		start()                                  # (if it was not going yet: it loads one once the consent is through)
		_toast(Loc.t("ad_none"), &"warning")
		_load_ad()
		return
	_showing = true
	_paid = false
	_log("watch: showing one (seen %d, money %d)" % [seen, G.money if G != null else -1])
	_admob.call("show_rewarded_ad")


## the developer's page (game.gd "dev"): today's ads again, to try them once more on a phone
func dev_reset() -> void:
	day = today()
	seen = 0
	_save()
	_rebuild()
	_load_ad()


## the money on the HUD's slate: it only changes when told (G._refresh_counts), and the euros of an ad were there but
## the slate went on saying 0 € (seen on LDPlayer, 8 Dec 2026: the user's «no me ha dado nada»)
func _counts() -> void:
	if G != null and G.has_method("_refresh_counts"):
		G._refresh_counts()


## a line in the log of a test build (godot.log on the phone: MATRI_PRUEBA)
func _log(msg: String) -> void:
	print("[anuncios] ", msg)


func buy() -> void:
	if premium:
		return
	if fake:
		_got_premium()
		return
	if _billing == null:
		_toast(Loc.t("ad_buy_fail"), &"warning")
		return
	var r = _billing.call("purchase", PRODUCT)
	if r is Dictionary and int(r.get("response_code", 0)) != 0:
		_toast(Loc.t("ad_buy_fail"), &"warning")


func privacy() -> void:
	if _admob == null or _consent_pending:
		return
	_consent_pending = true
	_admob.call("reset_consent_info")
	_admob.call("update_consent_info")


## the first game played each day in the ad-free version: DAILY euros (start_game)
func daily() -> void:
	if not premium or daily_day == today() or G == null or G.get("chavisca"):
		return
	daily_day = today()
	honor_plaque()
	G.money += DAILY
	G.add_pc(PC_DAILY, true)                 # (before Alberto's explanation of the P.C., kept on account)
	_counts()
	_save()
	_toast(Loc.t("ad_daily") % [DAILY, PC_DAILY])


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
		_rebuild()
	if st == 2 and _admob.call("is_consent_form_available"):
		_admob.call("load_consent_form")
	else:
		_on_form_done()


func _on_consent_failed(_e = null) -> void:
	_on_form_done()


func _on_form_loaded() -> void:
	_admob.call("show_consent_form")


func _on_form_done(_e = null) -> void:
	_consent_pending = false
	_load_ad()


func _load_ad() -> void:
	if _admob == null or not started or _consent_pending or _loading or ad_ready or premium or golismeo() or left() <= 0:
		return
	var consent = _admob.call("get_consent_status")
	if consent == null or int(consent.get("status")) not in [1, 3]:    # NOT_REQUIRED or OBTAINED
		return
	_loading = true
	_retry = 0.0
	_admob.call("load_rewarded_ad")


func _on_loaded(_info = null, _resp = null) -> void:
	_log("loaded")
	_loading = false
	ad_ready = true


func _on_load_failed(_info = null, _err = null) -> void:
	_log("failed to load")
	_loading = false
	ad_ready = false
	_retry = 60.0                                # (a minute, and again)


## paid the moment Google says the ad was earned (its own advice), not when it is closed; once for each ad shown
## (the user, 8 Dec 2026, on the phone: «Antes de verlo marcaba 2. Pero después de ver un solo anuncio ha bajado dos
## veces. Y no me ha dado nada»)
func _on_earned(_info = null, _reward = null) -> void:
	_log("earned (showing %s, paid %s, seen %d)" % [_showing, _paid, seen])
	if not _showing or _paid or left() <= 0:
		return
	_paid = true
	if day != today():
		day = today()
		seen = 0
	seen += 1
	_save()
	if G != null:
		G.money += REWARD
		G.add_pc(PC_AD, true)
		_counts()
		_log("paid: money %d, seen %d" % [G.money, seen])


func _on_show_failed(_info = null, _err = null) -> void:
	_log("failed to show")
	_showing = false
	_paid = false
	ad_ready = false
	_toast(Loc.t("ad_none"), &"warning")
	_load_ad()


func _on_closed(_info = null) -> void:
	_log("closed (showing %s, paid %s, money %d)" % [_showing, _paid, G.money if G != null else -1])
	if not fake:
		ad_ready = false
	if _showing and _paid:
		_toast(Loc.t("ad_thanks") % [REWARD, PC_AD])         # (now that the game is on the screen again)
	_showing = false
	_paid = false
	_rebuild()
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
		honor_unlocked.emit()
		_toast(Loc.t("ad_bought") % [DAILY, PC_DAILY])
		if G != null and G.get("phase") == "play":
			daily()
		honor_plaque()
		_rebuild()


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


func _toast(text: String, kind: StringName = &"info") -> void:
	if G != null and G.get("hud") != null:
		G.hud.toast(text, 3.0, G.menu != null and G.menu.visible, kind)


## the open menu again, if it is the pause page or the Premium window (an ad watched, the version bought)
func _rebuild() -> void:
	if G == null:
		return
	var m = G._active_menu() if G.has_method("_active_menu") else G.get("menu")
	if m != null and m.visible and (m.page == "pause" or m.page == "premium"):
		m.rebuild()


## the plaque of the «Vecino de honor» by your door (casa_fuera.gd), when the version is yours
func honor_plaque() -> void:
	if G == null or G.get("world") == null:
		return
	var cf = G.world.get("casa_fuera")
	if cf != null and cf.has_method("honor"):
		cf.honor(premium)
