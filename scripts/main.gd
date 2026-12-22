extends Node3D

const FISH = ["Common carp", "Mirror carp", "Grass carp", "Pike", "Perch", "Catfish", "Roach"]
const BAITS = ["Corn", "Sweet boilie", "Fishmeal boilie", "Pellets", "Worm", "Hemp", "Bread", "Spinner", "Soft lure"]
const SPOTS = ["Reeds", "Island", "Drop-off", "Open water"]
const METHODS = ["Carp / bottom", "Feeder", "Float", "Spinning"]
var cast_distance := 55
var waiting := false
var hooked := false
var timer := 0.0
var tension := 0.35
var progress := 0.0
var fish_name := ""
var status: Label
var strike: Button
var tension_bar: ProgressBar
var bait := "Sweet boilie"
var spot := "Drop-off"
var method := "Carp / bottom"
var lake := "Emerald Lake"

func _ready():
    _world()
    _ui()
    randomize()
    _say("Welcome to Emerald Angler. Choose your setup and cast.")

func _process(delta):
    if waiting:
        timer -= delta
        if timer <= 0:
            waiting = false
            strike.disabled = true
            _say("The fish moved away. Try another cast.")
    if hooked:
        tension = clampf(tension + sin(Time.get_ticks_msec() * 0.003) * delta * 0.18, 0.08, 1.0)
        progress += delta * (0.10 if tension < 0.82 else 0.025)
        if tension > 0.97:
            hooked = false
            _say("The line snapped. Ease the drag next time.")
        elif progress >= 1.0:
            hooked = false
            _say("Landed: %s · %.1f kg!" % [fish_name, randf_range(1.2, 12.5)])
    tension_bar.value = tension * 100.0

func _world():
    var env_node = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.7, 0.76, 0.68)
    env_node.environment = env
    add_child(env_node)
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -28, 0)
    add_child(sun)
    _box(Vector3(0, -0.2, -78), Vector3(190, 12, 90), Color(0.15, 0.22, 0.13))
    _box(Vector3(-92, -0.2, -10), Vector3(32, 10, 120), Color(0.16, 0.25, 0.14))
    _box(Vector3(92, -0.2, -10), Vector3(32, 10, 120), Color(0.16, 0.25, 0.14))
    var water = MeshInstance3D.new()
    var plane = PlaneMesh.new()
    plane.size = Vector2(190, 190)
    water.mesh = plane
    water.position = Vector3(0, 0, -25)
    var wm = StandardMaterial3D.new()
    wm.albedo_color = Color(0.035, 0.22, 0.20)
    wm.roughness = 0.18
    wm.metallic = 0.12
    water.material_override = wm
    add_child(water)
    for i in range(30):
        var tree = Node3D.new()
        tree.position = Vector3(-82 + i * 5.6, 0, -72 + sin(i * 0.7) * 8)
        add_child(tree)
        var trunk = MeshInstance3D.new()
        var tm = CylinderMesh.new()
        tm.top_radius = 0.18
        tm.bottom_radius = 0.3
        tm.height = 4
        trunk.mesh = tm
        trunk.position.y = 2
        var bark = StandardMaterial3D.new()
        bark.albedo_color = Color(0.19, 0.12, 0.07)
        trunk.material_override = bark
        tree.add_child(trunk)
        var crown = MeshInstance3D.new()
        crown.mesh = SphereMesh.new()
        crown.scale = Vector3(2.1, 2.8, 2.1)
        crown.position.y = 4.6
        var leaves = StandardMaterial3D.new()
        leaves.albedo_color = Color(0.10, 0.24, 0.12)
        crown.material_override = leaves
        tree.add_child(crown)
    for i in range(3):
        var rod = MeshInstance3D.new()
        var rm = CylinderMesh.new()
        rm.top_radius = 0.025
        rm.bottom_radius = 0.055
        rm.height = 4.4
        rod.mesh = rm
        rod.position = Vector3(-1.5 + i * 1.5, 2.1, 7)
        rod.rotation_degrees.z = -8
        var mat = StandardMaterial3D.new()
        mat.albedo_color = [Color(0.1,0.12,0.09), Color(0.12,0.17,0.2), Color(0.58,0.12,0.07)][i]
        rod.material_override = mat
        add_child(rod)
    var camera = Camera3D.new()
    camera.position = Vector3(0, 3.6, 12)
    camera.rotation_degrees = Vector3(-8, 0, 0)
    camera.current = true
    add_child(camera)

func _box(pos: Vector3, size: Vector3, color: Color):
    var node = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    node.material_override = mat
    add_child(node)

func _ui():
    var layer = CanvasLayer.new()
    add_child(layer)
    var panel = PanelContainer.new()
    panel.position = Vector2(16, 14)
    panel.custom_minimum_size = Vector2(430, 0)
    layer.add_child(panel)
    var col = VBoxContainer.new()
    panel.add_child(col)
    var title = Label.new()
    title.text = "EMERALD ANGLER  ∞"
    title.add_theme_font_size_override("font_size", 24)
    col.add_child(title)
    var economy = Label.new()
    economy.text = "UNLIMITED SILVER · FREE SHOP & TRAVEL"
    col.add_child(economy)
    var locations = OptionButton.new()
    for item in ["Emerald Lake", "Silver River", "Mountain Reservoir", "Willow Pond", "Wild Delta"]:
        locations.add_item(item)
    locations.item_selected.connect(func(i): lake = locations.get_item_text(i); _say("Travelled to %s — free!" % lake))
    col.add_child(locations)
    var row = HBoxContainer.new()
    col.add_child(row)
    var spots = OptionButton.new()
    for item in SPOTS: spots.add_item(item)
    spots.select(2)
    spots.item_selected.connect(func(i): spot = spots.get_item_text(i))
    row.add_child(spots)
    var baits = OptionButton.new()
    for item in BAITS: baits.add_item(item)
    baits.item_selected.connect(func(i): bait = baits.get_item_text(i))
    row.add_child(baits)
    var methods = OptionButton.new()
    for item in METHODS: methods.add_item(item)
    methods.item_selected.connect(func(i): method = methods.get_item_text(i))
    col.add_child(methods)
    var actions = HBoxContainer.new()
    col.add_child(actions)
    var cast = Button.new()
    cast.text = "CAST"
    cast.pressed.connect(_cast)
    actions.add_child(cast)
    strike = Button.new()
    strike.text = "STRIKE"
    strike.disabled = true
    strike.pressed.connect(_strike)
    actions.add_child(strike)
    var reel = Button.new()
    reel.text = "REEL"
    reel.pressed.connect(_reel)
    actions.add_child(reel)
    tension_bar = ProgressBar.new()
    tension_bar.max_value = 100
    tension_bar.value = 35
    col.add_child(tension_bar)
    status = Label.new()
    status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status.custom_minimum_size.y = 58
    col.add_child(status)
    var shop = Button.new()
    shop.text = "FREE TACKLE SHOP · EVERYTHING UNLOCKED"
    shop.pressed.connect(func(): _say("All tackle, bait and accessories are unlocked for free."))
    col.add_child(shop)
    var guide = Button.new()
    guide.text = "FISH / BAIT GUIDE"
    guide.pressed.connect(func(): _say("Carp: corn, boilies, pellets. Pike: spinner/lure. Perch: worm/lure. Catfish: worm/pellets. Roach: worm/bread."))
    col.add_child(guide)

func _cast():
    if waiting or hooked: return
    waiting = true
    timer = randf_range(4, 12)
    strike.disabled = false
    _say("Cast to %s with %s. Watching the rod tip…" % [spot, bait])

func _strike():
    if not waiting: return
    waiting = false
    strike.disabled = true
    var choices = _compatible_fish()
    if choices.is_empty():
        _say("No fish matched that bait and method here. Change your setup.")
        return
    if randf() > 0.78:
        _say("Missed the bite. Try again.")
        return
    fish_name = choices.pick_random()
    hooked = true
    tension = 0.42
    progress = 0.0
    _say("FISH ON! Tap REEL and keep the tension controlled.")

func _compatible_fish() -> Array:
    var matches = []
    if bait in ["Corn", "Sweet boilie", "Fishmeal boilie", "Pellets", "Hemp"] and method in ["Carp / bottom", "Feeder"]:
        matches.append_array(["Common carp", "Mirror carp"])
    if bait in ["Corn", "Bread", "Hemp"] and method in ["Float", "Feeder"]:
        matches.append("Grass carp")
    if bait in ["Spinner", "Soft lure"] and method == "Spinning":
        matches.append("Pike")
    if bait in ["Worm", "Soft lure", "Spinner"] and method in ["Spinning", "Float"]:
        matches.append("Perch")
    if bait in ["Worm", "Pellets"] and method in ["Carp / bottom", "Feeder"]:
        matches.append("Catfish")
    if bait in ["Worm", "Bread", "Corn"] and method in ["Float", "Feeder"]:
        matches.append("Roach")
    return matches

func _reel():
    if not hooked:
        _say("No fish hooked. Cast first.")
        return
    tension = clampf(tension + 0.10, 0.05, 1.0)
    progress += 0.18
    if progress >= 1:
        hooked = false
        _say("Landed %s · %.1f kg!" % [fish_name, randf_range(0.2, 15.0)])
    else:
        _say("Reeling… line tension %.0f%%" % (tension * 100))

func _say(message: String):
    if is_instance_valid(status):
        status.text = message
