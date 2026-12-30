extends RefCounted
## How the game's last process ended, asked of Android (ImportarCoconia with Sistemas, 13 Dec 2026).
##
## Why: a mark left on disk while something is read (a trip's, viaje.gd MARK; the safe start's, settings.gd) says the
## last start never got there, but not why. On a phone the commonest way is no death of the game's: Home pressed while
## it loads, and Android closing the game it no longer shows to have its memory back (seen on the RMX5051: 8 s after
## Home, in the middle of a trip; the game's own notice of being put away never came, its thread busy reading the
## town). Android keeps the reason of every process's end (ActivityManager.getHistoricalProcessExitReasons, Android 11
## on) and how much the process mattered then: on the screen, or put away. Asked through Godot's own AndroidRuntime
## (4.4 on), no plugin of ours.
##
## Anywhere else, or when Android will not say, nothing is known ({"known": false}, away() false) and whoever asks
## goes on as before this was written: the mark is a death.

const ON_SCREEN := 200                # RunningAppProcessInfo.IMPORTANCE_VISIBLE: at or under it the game was being shown
const LOW_MEMORY := 3                # ApplicationExitInfo.REASON_LOW_MEMORY
const CRASH := 4                      # ApplicationExitInfo.REASON_CRASH: the game's own fall, wherever it was
const CRASH_NATIVE := 5               # ...REASON_CRASH_NATIVE
const ANR := 6                        # ...REASON_ANR: hung
const USER_REQUESTED := 10            # ...REASON_USER_REQUESTED: stopped or swiped away by the player
const USER_STOPPED := 11              # ...REASON_USER_STOPPED
const LOOK_AT := 8                    # the last ends asked for (the web view's own processes are among the game's)

static var fake = null                # the self-test's answer (a Dictionary), instead of Android's
static var _known = null              # asked once a start

## {"known": true, "reason", "importance", "status", "time_ms"} of the game's last process ("time_ms": when, as
## Time.get_unix_time_from_system() * 1000 counts); {"known": false} if it cannot be known
static func last() -> Dictionary:
	if fake is Dictionary:
		return fake
	if _known is Dictionary:
		return _known
	_known = _ask()
	if OS.get_cmdline_user_args().has("--timing"):
		print("salida: the game's last process, as %s %s tells it: %s" % [OS.get_name(), OS.get_version(), str(_known)])
	return _known

static func _ask() -> Dictionary:
	var none := {"known": false}
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return none
	var rt = Engine.get_singleton("AndroidRuntime")
	if rt == null:
		return none
	var ctx = rt.getApplicationContext()
	if ctx == null:
		return none
	var am = ctx.getSystemService("activity")
	if am == null or not am.has_java_method("getHistoricalProcessExitReasons"):      # (before Android 11 there is no such list)
		return none
	var pkg := String(ctx.getPackageName())
	var list = am.getHistoricalProcessExitReasons(pkg, 0, LOOK_AT)
	if list == null:
		return none
	# Java List.get(index) collides with Object.get in Godot 4.7.2. It
	# returned null even with a nonempty history on the RMX5051. Iterate
	# the Java list directly and keep the native Array path too.
	var entries = null if list is Array else list.iterator()
	if not list is Array and entries == null:
		return none
	var n: int = (list as Array).size() if list is Array else int(list.size())
	for i in mini(n, LOOK_AT):                       # (the newest first)
		var e = (list as Array)[i] if list is Array else entries.next()
		if e == null or String(e.getProcessName()) != pkg:
			continue                                 # (a process of the web view's, the ads': not the game)
		# Last sample in kB, possibly zero. Neither figure is a peak.
		return {"known": true, "reason": int(e.getReason()), "importance": int(e.getImportance()),
			"status": int(e.getStatus()), "time_ms": int(e.getTimestamp()),
			"rss_kb": int(e.getRss()), "pss_kb": int(e.getPss())}
	return none

## `d` (last()'s) is of a process that ended since `since_ms` (0: whenever) with the game put away, or closed by the
## player: no death of the game's. A fall or a hang of its own is one wherever the game was; and so is whatever is
## not known
static func away(d: Dictionary, since_ms: int = 0) -> bool:
	if not bool(d.get("known", false)):
		return false
	if since_ms > 0 and int(d.get("time_ms", 0)) < since_ms:
		return false                                 # (an older end: the one that left the mark was not told)
	var reason := int(d.get("reason", 0))
	if reason in [CRASH, CRASH_NATIVE, ANR]:
		return false
	return int(d.get("importance", 0)) > ON_SCREEN or reason in [USER_REQUESTED, USER_STOPPED]
