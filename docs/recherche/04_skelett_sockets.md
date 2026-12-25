# Skelett-Animation und Accessoire-Sockets in Godot 4

## Aufbau eines Tier-Rigs (Skeleton2D)

1. Je Körperteil ein `Polygon2D` mit Textur. Den Umriss im **UV-Editor** zeichnen (Modus „Points“).
2. `Skeleton2D` als Wurzel, darin eine `Bone2D`-Hierarchie (z. B. Hüfte → Rumpf → Kopf → Ohren, Hüfte → Beine, Rumpf → Schwanz).
3. **Rest Pose** setzen: `Skeleton2D` wählen → Toolbar „Overwrite Rest Pose“. Nach dem Hinzufügen oder Umbenennen von Bones erneut setzen.
4. Bei jedem `Polygon2D` die Property `skeleton` auf das `Skeleton2D` zeigen lassen. Danach im UV-Editor unter „Bones“ → „Sync Bones to Polygon“ und Gewichte malen (weiß = voll, schwarz = keine).
5. **Bones animieren, nicht die Polygone.** In Biegezonen interne Vertices ergänzen und neu gewichten.
6. Technisches Limit: Pro Vertex werden maximal die **4 stärksten Bones** übernommen und die Gewichte normiert (`polygon_2d.cpp`). `Polygon2D.skeleton` ist ein `NodePath`.

## Accessoires über Sockets

- `Bone2D` ist ein `Node2D`. Ein `Sprite2D`/`Node2D` **als Kind** des passenden Bone ist der Socket und folgt der Bone-Transform automatisch. `BoneAttachment` gilt nur für 3D/Skeleton3D.
- Für starre Teile (Hut, Schal, Rucksack, Werkzeug) reicht das. Für weiche Teile ein eigenes `Polygon2D` mit `skeleton` und Gewicht 1.0 auf den Ziel-Bone.
- Empfehlung: Je Tier eigene End-Bones als Socket-Anker (`socket_kopf`, `socket_ruecken`, `socket_pfote`). Rest Pose nicht vergessen.
- Zeichenreihenfolge = Baumreihenfolge im Skeleton; für vor/hinter dem Körper `z_index` setzen.
- Platzierung in Daten: `socket` (Name), `offset` (Vector2), `scale` (Vector2), `rotation` (Grad). Freie Pixel-Koordinaten nur als dokumentierte Ausnahme.
- Charakter nach links drehen: Wurzel-Node flippen (`scale.x = -1`), Sockets folgen automatisch.
- Varianten mit anderer Form lieber als mehrere `Polygon2D` ein-/ausblenden statt Textur tauschen.

## Animationen

- `AnimationPlayer` mit Bone-Posen-Tracks (Rotation/Position) für Zustände: Laufen, Fressen, Schlafen, Spielen, Arbeiten.
- Animationen über `AnimationTree` oder einfache `play()`-Aufrufe je Zustand; Zustandsmaschine (`enum`) in GDScript.
- `Sprite2D` mit `Polygon2D` und `Texture2D` in `assets/rigs/` ablegen; `.tscn`-Rigs je Tier.

## Quellen

- Godot 2D-Skelette: https://docs.godotengine.org/en/stable/tutorials/animation/2d_skeletons.html
- Bone2D: https://docs.godotengine.org/en/stable/classes/class_bone2d.html
- Polygon2D: https://docs.godotengine.org/en/stable/classes/class_polygon2d.html
- polygon_2d.cpp (4-Bone-Limit): https://github.com/godotengine/godot/blob/master/scene/2d/polygon_2d.cpp
- Forumshinweise zur Deformation: https://forum.godotengine.org/t/polygon2d-skeleton-deformation-some-tips-tricks/46379
