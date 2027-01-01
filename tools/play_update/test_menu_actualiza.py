"""Check the real settings menu and the late Play offer without entering the world."""
from pathlib import Path
import tempfile, subprocess, os, sys
root = Path(__file__).resolve().parents[2]
engine = sys.argv[1] if len(sys.argv)>1 else "godot"
with tempfile.TemporaryDirectory(prefix='matri-parse-') as tmp, tempfile.TemporaryDirectory(prefix='test-update-', dir=root/'godot') as rel:
    folder=Path(rel)
    env=dict(os.environ, APPDATA=tmp,LOCALAPPDATA=tmp)
    (folder/'test.gd').write_text('''extends Node
class TestPlay extends "res://scripts/actualiza.gd":
    func is_play_build() -> bool:
        return true
func _ready() -> void:
    var game_script = load("res://scripts/game.gd")
    var selftest = load("res://scripts/selftest.gd")
    if not game_script.can_instantiate() or not selftest.can_instantiate():
        get_tree().quit(1)
        return
    var g = game_script.new()
    var update = TestPlay.new()
    g.actualiza = update
    update.setup(g)
    update.dry = true
    update.platform_override = "Android"
    update.mine = "0.5.0"
    update.state = "asking"
    var saved = Loc.lang
    for language in Loc.LANGS:
        Loc.lang = language
        var rows: Array = g._menu_page("settings")["items"]
        assert(rows.size() == 5 and rows[3].text == Loc.t("upd_store") and rows[3].text.contains("Google Play"))
        rows[3]["do"].call()
        assert(update.opened == update.PLAY_STORE)
        print("SETTINGS_OK ",language, " ", rows[3].text)
    Loc.lang = saved
    update._play_info(2, 505, false, false)
    assert(g._first_page() == "update" and g._first_page() == "main")
    assert(g._menu_page("update")["items"].size() == 2)
    assert(g._menu_page("main")["items"][0].text == Loc.t("menu_update") % "0.5.5")
    print("UPDATE_MENU_OK")
    update.free()
    # Game._ready normally attaches the bike system when building the town.
    if is_instance_valid(g.recadera) and not g.recadera.get_parent():
        g.recadera.free()
    g.free()
    get_tree().quit()
''',encoding='utf8')
    (folder/'test.tscn').write_text('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://'+folder.name+'/test.gd" id="1"]\n[node name="Test" type="Node"]\nscript = ExtResource("1")\n')
    r=subprocess.run([engine,'--headless','--path',str(root/'godot'),'res://'+folder.name+'/test.tscn','--quit-after','180','--audio-driver','Dummy','--','--selftest'],env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=140)
    s=r.stdout.decode('utf8',errors='replace')
    print(ascii(s[:1800]))
    if r.returncode or 'ERROR:' in s or 'leaked' in s or 'UPDATE_MENU_OK' not in s:raise SystemExit(1)
