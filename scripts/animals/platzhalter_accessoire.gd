extends Sprite2D
## Accessoire-Platzhalter als Sprite2D (Agent 4) - KEINE Vektor-/Polygon-Grafik mehr.
## Zeigt das austauschbare PNG res://assets/art/accessoires/platzhalter.png (1:1 ueberschreibbar).
## Wird von scripts/animals/tier.gd nicht mehr benoetigt (dort erzeugt _accessoire_sprite_erzeugen
## den Sprite2D direkt); bleibt als einfacher Baustein fuer Vorschau/Tests erhalten.

const PLATZHALTER_BILD: String = "res://assets/art/accessoires/platzhalter.png"

## Slot, fuer den der Platzhalter steht: "kopf", "ruecken" oder "pfote".
@export var slot: String = "kopf"
## Tint-Farbe (aus der Accessoire-ID abgeleitet).
@export var farbe: Color = Color("e8c56a")


func _ready() -> void:
	centered = true
	if texture == null and ResourceLoader.exists(PLATZHALTER_BILD):
		var ressource: Resource = load(PLATZHALTER_BILD)
		if ressource is Texture2D:
			texture = ressource as Texture2D
