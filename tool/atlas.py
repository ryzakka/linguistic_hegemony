"""Build the playable 1 January 1900 approximation. Python 3.12, Shapely 2.2.
Inputs: Natural Earth 1:50m country and lake GeoJSON. See tool/README.md.
Coordinates here are longitude, latitude. Modern polygons are a coastline
source, not a claim that present international boundaries existed in 1900.
"""

import hashlib
import json
import sys
from pathlib import Path

import shapely as geo
from shapely.geometry import Polygon, box, shape
from shapely.ops import polylabel


def features(path, digest):
    data = Path(path).read_bytes()
    assert hashlib.sha256(data).hexdigest() == digest, "Check input revision"
    return json.loads(data)["features"]


countries = features(
    sys.argv[1], "3e458fc036ad0a66411f2c1e6cac49c5d7bfb81cb1123bc513b22511a2b7fdeb"
)
lakes = features(
    sys.argv[2], "d350b75978b26fe839b797c2c529b2fb8f47fb3983c03f4964e36d5df9378a52"
)
g = {f["properties"]["ADM0_A3"]: shape(f["geometry"]) for f in countries}


def cede(src, dst, mask):
    # Transfer a piece once, so both sides share the same frontier.
    cut = Polygon(mask) if isinstance(mask, list) else mask
    part = g[src] & cut
    assert part.area > 0, (src, dst)
    g[src] = g[src] - cut
    g[dst] = g.get(dst, Polygon()) | part


def islands(src, dst, bounds):
    cede(
        src,
        dst,
        geo.union_all(
            [p for p in geo.get_parts(g[src]) if bounds.contains(p.centroid)]
        ),
    )


# Americas. The canal zone did not yet exist. Labrador is a coastal claim.
cede(
    "CAN",
    "NFL",
    [
        (-60, 45),
        (-50, 45),
        (-50, 61),
        (-65, 61),
        (-61, 56),
        (-56, 52),
        (-57, 51.5),
        (-59.6, 49),
    ],
)
cede("USA", "HAW", box(-165, 17, -150, 25))
cede("FRA", "GUF", box(-56, 1, -48, 7))
cede("BRA", "BOL", [(-74, -7.3), (-70, -9), (-66, -10.4), (-68, -12), (-74, -11)])
cede("PRY", "BOL", [(-64, -19), (-57.9, -19), (-58.4, -22), (-62, -24.5)])
# Europe. Partition of Poland, Baltic provinces, Galicia & Austria-Hungary.
cede(
    "FRA",
    "DEU",
    [(5.9, 49.5), (6.0, 48.95), (7.0, 48.5), (7.1, 47.55), (7.7, 47.6), (9, 49.5)],
)
cede("BEL", "DEU", [(6.02, 50.8), (6.0, 50.4), (6.15, 50.1), (6.6, 50.2), (6.6, 51)])
cede("DNK", "DEU", [(8, 55.45), (9.5, 55.28), (10.2, 55.04), (10.2, 54.5), (8, 54.5)])
cede(
    "POL",
    "AUT",
    [
        (18.8, 49.95),
        (19.5, 50.1),
        (20.5, 50.12),
        (22, 50.8),
        (24.3, 50.46),
        (24.6, 48),
        (18.8, 48),
    ],
)
cede(
    "POL",
    "DEU",
    [
        (14, 56),
        (23, 56),
        (22.9, 54),
        (22.8, 53.4),
        (20, 53.1),
        (18.8, 52.85),
        (17.9, 52.3),
        (18.1, 51.7),
        (18.65, 51.1),
        (19.18, 50.2),
        (18.6, 49),
        (14, 49),
    ],
)
cede("RUS", "DEU", box(18, 54, 22.99, 55.4))
cede("LTU", "DEU", [(20.8, 56), (21.5, 55.85), (22, 55.05), (20.7, 55.1)])
cede(
    "UKR",
    "AUT",
    [
        (21, 51),
        (24, 50.4),
        (25, 50.14),
        (26.35, 50),
        (26.3, 48.6),
        (27.3, 48.45),
        (26.3, 47.5),
        (21, 47),
    ],
)
cede(
    "ROU",
    "AUT",
    [
        (19, 49),
        (26.1, 49),
        (26.3, 47.4),
        (25.9, 46.6),
        (26.45, 45.7),
        (24.3, 45.45),
        (22.55, 45.1),
        (22.4, 44.55),
        (19, 44.6),
    ],
)
cede(
    "ITA",
    "AUT",
    [
        (9.9, 47.5),
        (10.6, 45.8),
        (11.4, 45.75),
        (12.3, 46.55),
        (13, 46.4),
        (13.4, 45.3),
        (14, 45.2),
        (14, 47.5),
    ],
)
cede("GRC", "CRT", box(23, 34, 26.5, 35.8))
cede(
    "GRC",
    "TUR",
    [
        (19, 42.5),
        (27, 42.5),
        (30, 36),
        (25, 35.9),
        (25, 37.8),
        (24, 39.6),
        (22.6, 39.95),
        (21.1, 39.55),
        (20.95, 39.05),
        (20, 39.4),
    ],
)
cede(
    "BGR",
    "TUR",
    [
        (22.8, 41.8),
        (23.5, 42.14),
        (24.4, 41.6),
        (25.4, 41.8),
        (26.5, 41.91),
        (28.5, 42.15),
        (28, 40),
        (22.9, 40),
    ],
)
cede(
    "SRB",
    "AUT",
    [(18, 46.5), (21.6, 46.5), (21.5, 44.7), (20.47, 44.85), (19.3, 44.88), (18, 45)],
)
cede("SRB", "TUR", [(18, 43.9), (20.3, 43.46), (21.3, 42.7), (20, 42), (18, 42)])
cede("MNE", "TUR", [(18.8, 43.7), (19.5, 42.9), (20.1, 42.35), (21, 43.7)])
cede(
    "RUS",
    "FIN",
    [(27, 61), (30, 60.1), (31, 60.55), (31.6, 62.7), (30.9, 63.1), (28, 62)],
)
# Sahara and equatorial Africa. Boundaries of effective control are especially
# uncertain here. The Lake Chad campaign and the Boer War are still under way.
for k in ("DZA", "MLI", "NER"):
    cede(
        k,
        "TRG",
        [
            (-3, 21),
            (1, 25),
            (8, 25),
            (11.2, 23.9),
            (12.4, 19),
            (8.6, 15),
            (2.5, 15.4),
            (-3, 17.1),
        ],
    )
cede("TCD", "WAD", [(17.7, 17), (24, 17), (24, 10.4), (19, 10.8), (17.7, 12.4)])
cede("GHA", "ASH", [(-2.8, 8.3), (-0.5, 8.2), (-0.35, 6.65), (-1.4, 5.94), (-2.6, 6.3)])
cede(
    "GHA",
    "TGO",
    [(0.1, 11.5), (-0.18, 9.5), (0.1, 8.4), (0, 6.8), (0.8, 5.95), (1.8, 11.5)],
)
cede(
    "NGA",
    "NGN",
    [
        (2, 14.5),
        (15, 14.5),
        (15, 7),
        (10.4, 7.55),
        (8, 7.15),
        (6.8, 7.7),
        (4, 8.35),
        (2, 8.6),
    ],
)
cede(
    "NGN",
    "SOK",
    [
        (2.5, 14.5),
        (10.5, 14),
        (11.6, 11.2),
        (14, 9.5),
        (12, 8.5),
        (8, 9.2),
        (5.5, 8.5),
        (3.5, 10),
    ],
)
for k in ("NGN", "TCD", "CMR"):
    cede(
        k,
        "RAB",
        [(11.6, 13.9), (16.9, 13.7), (17.9, 10.2), (13.9, 10.55), (11.3, 11.6)],
    )
cede("SOM", "KEN", [(40, 4.5), (42.2, 4.2), (42.5, 2.3), (42.8, 0), (42, -2), (40, -2)])
islands("TZA", "ZAN", box(39.12, -6.55, 40.1, -4.7))
cede(
    "ZAF",
    "TRV",
    [
        (24.9, -21),
        (25.75, -25.75),
        (24.8, -27.6),
        (26.6, -26.75),
        (29.5, -27.5),
        (30.1, -27.35),
        (32.9, -27.25),
        (33, -21),
    ],
)
cede(
    "ZAF",
    "NAT",
    [
        (29.4, -27.45),
        (28.95, -28.6),
        (29.65, -29.5),
        (29.1, -31.1),
        (33, -30.3),
        (33, -26),
        (30, -26),
    ],
)
cede(
    "ZAF",
    "OFS",
    [
        (24.8, -27.4),
        (24.7, -29.1),
        (25.2, -30.55),
        (26.8, -30.63),
        (28.1, -30),
        (28.9, -28.6),
        (29.7, -27.1),
        (26.5, -26.1),
    ],
)
# Asia and the Pacific
cede(
    "SAU",
    "HEJ",
    [
        (34, 33),
        (37.4, 29),
        (40.1, 25.1),
        (41.3, 21.8),
        (43.4, 18.1),
        (41, 16.5),
        (32, 20),
    ],
)
cede("SAU", "HEJ", [(46, 30.5), (48, 26), (49.4, 23.6), (52, 24.5), (51, 30)])
cede(
    "YEM",
    "ADN",
    [
        (42.8, 12.45),
        (44.3, 13.65),
        (45.7, 13.8),
        (46.7, 15.6),
        (47, 17.7),
        (55, 19),
        (55, 11),
    ],
)
for k in ("UZB", "TJK", "TKM"):
    cede(
        k,
        "BUK",
        [
            (62.2, 40.6),
            (65, 40.8),
            (66, 39.25),
            (68, 38.9),
            (70.7, 39.25),
            (73, 37.2),
            (69, 36),
            (66, 37),
            (63, 39),
        ],
    )
for k in ("UZB", "TKM"):
    cede(k, "KHI", [(57, 43.1), (59.4, 43.3), (61.5, 41.15), (60, 40.3), (56.7, 41)])
cede(
    "IND",
    "PAK",
    [
        (74, 32.9),
        (76.8, 32.15),
        (77.6, 30.5),
        (77, 28.2),
        (75, 28.55),
        (70, 27.4),
        (68, 32),
    ],
)
cede(
    "IND",
    "BGD",
    [(83.5, 27.5), (84.2, 23.5), (84, 19.5), (87, 19), (92, 22), (92, 27.8)],
)
cede("RUS", "CHN", [(89.6, 51.2), (91, 52.3), (96.8, 52.6), (98, 50), (94, 49)])
islands("RUS", "JPN", box(145.55, 42, 156.5, 51))
cede(
    "KHM",
    "THA",
    [
        (101, 14.2),
        (104.8, 14.6),
        (104.35, 13.35),
        (103.3, 12.55),
        (102.4, 11.3),
        (101, 11),
    ],
)
cede("LAO", "THA", [(99, 19.9), (100.5, 20.5), (102, 19.85), (101.7, 17.45), (99, 17)])
cede(
    "MYS",
    "THA",
    [(99, 7.2), (100.45, 5.55), (101.4, 5.9), (102, 4.6), (103.6, 4.5), (104, 7.5)],
)
cede("MYS", "NBO", [(115, 7.7), (115.2, 5), (116, 4.2), (117, 4), (120, 4), (120, 8)])
cede("MYS", "SAR", box(108, 0, 120, 8))
cede(
    "IDN",
    "ACE",
    [
        (94, 6.5),
        (98.25, 5.35),
        (97.95, 4.15),
        (97.6, 3.45),
        (97.9, 2.32),
        (96.5, 2.15),
        (94, 3.5),
    ],
)
cede(
    "PNG",
    "GNG",
    [
        (140, -5),
        (144, -6),
        (147, -8),
        (148, -8),
        (148.7, -7),
        (159, -7),
        (159, 1),
        (140, 1),
    ],
)

# Before federation, the Northern Territory was part of South Australia.
islands("AUS", "TAS", box(143, -44, 149, -39.35))
cede("AUS", "WAA", box(110, -37, 129, -10))
cede(
    "AUS",
    "SAA",
    [(129, -10), (138, -10), (138, -26), (141, -26), (141, -39), (129, -39)],
)
cede(
    "AUS",
    "QLD",
    [
        (138, -9),
        (156, -9),
        (156, -28.1),
        (153, -28.3),
        (151, -28.95),
        (149, -28.6),
        (148, -29),
        (141, -29),
        (141, -26),
        (138, -26),
    ],
)
cede(
    "AUS",
    "VIC",
    [
        (141, -34),
        (142.2, -34.2),
        (143.55, -34.6),
        (144.12, -35.94),
        (146, -36),
        (147.8, -35.94),
        (148.2, -36.8),
        (150, -37.6),
        (150, -39.6),
        (141, -39.6),
    ],
)
# A few very small states are grouped with surrounding simulation areas.
# The central point drives transportation and hit testing on distant views.
rows = {}
used = set()
water = geo.union_all(
    [shape(f["geometry"]) for f in lakes if shape(f["geometry"]).area > 0.55]
)
parts = []
for line in Path("tool/territories.psv").read_text().splitlines():
    if line.startswith("#"):
        continue
    key, template, weight, codes, regime, title, note, *after = line.split("|")
    sources = codes.split()
    assert key not in rows and not used.intersection(sources)
    used.update(sources)
    shape0 = geo.union_all([g[k] for k in sources])
    if water.intersects(shape0):
        shape0 = shape0 - water
    polys = [p for p in geo.get_parts(shape0) if p.geom_type == "Polygon"]
    main = max(polys, key=lambda p: p.area)
    xy = polylabel(main, tolerance=0.02)
    anchor = {
        "CAN": (54, -106),
        "RUS": (60, 84),
        "AUS": (-32, 147),
        "IDN": (-7.4, 110.3),
        "AUT": (47.2, 18.3),
        "FIN": (64, 26),
        "UKR": (50.1, 30.2),
        "PHL": (15.1, 121),
        "JPN": (36, 138.1),
        "CHN": (36, 101),
        "BRA": (-11, -52),
        "IND": (21, 78),
    }.get(key)
    if anchor:
        xy = geo.Point(*anchor[::-1])
        assert shape0.contains(xy), key
    rows[key] = dict(
        profile=template,
        weight=float(weight),
        regime=regime,
        title=title,
        note=note,
        free=after[0] if after else title,
        point=[round(xy.y, 4), round(xy.x, 4)],
        neighbors=[],
        rings=[],
    )
    for p in polys:
        if p.area > 0.01 or p is main:
            parts.append((key, p))
# Calculate real land connections before simplifying. Do not create a land
# link between regions that meet only at one corner.
index = geo.STRtree([p for k, p in parts])
for i, (k, p) in enumerate(parts):
    for j in index.query(p):
        other, q = parts[j]
        if i <= j or k == other or other in rows[k]["neighbors"]:
            continue
        if p.intersection(q).length > 0.008:
            rows[k]["neighbors"].append(other)
            rows[other]["neighbors"].append(k)
simplified = geo.coverage_simplify([p for k, p in parts], 0.055)
for (key, original), approx in zip(parts, simplified):
    if (
        original.area < 0.25
        and not approx.contains(geo.Point(*rows[key]["point"][::-1]))
        and original.contains(geo.Point(*rows[key]["point"][::-1]))
    ):
        approx = original
    clean = geo.set_precision(geo.make_valid(approx), 0.0001)
    for poly in geo.get_parts(clean):
        if poly.geom_type != "Polygon":
            continue
        for ring in [poly.exterior, *poly.interiors]:
            if ring != poly.exterior and Polygon(ring).area < 0.002:
                continue
            xy = [round(n * 10000) for x, y in ring.coords[:-1] for n in (y, x)]
            rows[key]["rings"].append(xy)
for key, row in rows.items():
    assert row["regime"] == "-" or row["regime"].lstrip("=") in rows
    row["neighbors"].sort()
    print(key, row["point"], " ".join(row["neighbors"]))
out = Path("lib/features/map/domain/atlas_data.g.dart")
with out.open("w") as f:
    f.write(
        """// Generated by tool/atlas.py from Natural Earth and tool/territories.psv.
// Do not format this embedded offline dataset.
// dart format off
const atlasData = r'''{
"""
    )
    f.write(
        ",\n".join(
            json.dumps(key)
            + ":"
            + json.dumps(row, ensure_ascii=False, separators=(",", ":"))
            for key, row in rows.items()
        )
    )
    f.write("\n}''';\n")
