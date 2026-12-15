# Builds the base terrain of the Forsena continent from the region grid written
# by continent-regions.ps1: one ground per kingdom, sea along the coast, nothing
# else. Cities come from tools/map/cities/*.ps1 (built with city-kit.ps1) and are
# stamped over the terrain. Borders are added afterwards in the map editor
# (Edit > Border Options > Borderize Map).
#
# Output is a draft OTBM (version 2, which Canary accepts) to open in the map
# editor and import into the main map. It is never written over the main map.
param(
	[string]$Regions = (Join-Path $env:TEMP 'forsena-continent\regions.txt'),
	[string]$Out = (Join-Path $env:TEMP 'forsena-continent\forsena-continent.otbm'),
	[int]$Scale = 1,
	[int]$BaseX = 31000,
	[int]$BaseY = 31000,
	[int]$SeaMargin = 12
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.IO;
using System.Collections.Generic;
public static class Continent {
	// Tiles stamped over the terrain by the city scripts: key Key(x, y, z), value ground then items.
	public static Dictionary<long, List<int>> Over = new Dictionary<long, List<int>>();
	public static long Key(int x, int y, int z) { return (long)z * 4294967296L + (long)x * 65536L + y; }
	public static int Ground(char k, int x, int y) { return Pick(k, x, y); }
	// Ground items per region, with weights, taken from the map editor's brushes.
	static readonly Dictionary<char, int[][]> Grounds = new Dictionary<char, int[][]> {
		// Norgard: snow brush (mostly 799, with the patterned snow tiles mixed in).
		{ 'N', new[] { new[] { 799, 240 }, new[] { 6580, 10 }, new[] { 6581, 10 }, new[] { 6582, 10 }, new[] { 6583, 10 }, new[] { 6584, 10 }, new[] { 6585, 10 }, new[] { 6586, 10 }, new[] { 6587, 10 }, new[] { 6588, 10 }, new[] { 6589, 10 } } },
		// New Almekia: the vivid plain grass brush.
		{ 'A', new[] { new[] { 1019, 1 } } },   // jungle grass: lighter, sunlit
		// Esgares: the same grass; its military character comes from roads, forts and camps built by hand.
		{ 'E', new[] { new[] { 4515, 2500 }, new[] { 7761, 2500 }, new[] { 4517, 25 }, new[] { 4518, 25 }, new[] { 4519, 25 }, new[] { 4520, 25 }, new[] { 4521, 25 }, new[] { 4522, 25 } } },
		// Leonia: lush grass, pale and quiet.
		{ 'L', new[] { new[] { 11711, 1 }, new[] { 11712, 1 }, new[] { 11713, 1 }, new[] { 11715, 1 }, new[] { 11717, 1 }, new[] { 11718, 1 } } },
		// Caerleon: open steppe (krailos grass brush), land for herds and hunters.
		{ 'C', new[] { new[] { 22348, 100 }, new[] { 22349, 100 }, new[] { 22350, 100 }, new[] { 22351, 1 }, new[] { 22352, 2 }, new[] { 22353, 2 }, new[] { 22354, 2 } } },
		// Iscalio: dark grass.
		{ 'I', new[] { new[] { 106, 8 }, new[] { 108, 1 }, new[] { 109, 1 } } },
		// Mountain rock (impassable; the editor adds the cliff borders).
		{ 'M', new[] { new[] { 1128, 1 } } },
		// Sea.
		{ '.',new[] { new[] { 4597, 3 }, new[] { 4598, 1 }, new[] { 4599, 1 }, new[] { 4600, 1 }, new[] { 4601, 1 }, new[] { 4602, 1 } } },
	};

	// Trees per region: woods where the noise is high, a few strays elsewhere.
	static readonly Dictionary<char, int[][]> Trees = new Dictionary<char, int[][]> {
		// Norgard: snowy firs, some dead snowy trees.
		{ 'N', new[] { new[] { 3609, 10 }, new[] { 4433, 10 }, new[] { 7023, 10 }, new[] { 3608, 3 }, new[] { 7020, 2 }, new[] { 7021, 2 } } },
		// Esgares: common oak and fir.
		{ 'E', new[] { new[] { 3614, 20 }, new[] { 3616, 10 }, new[] { 3621, 15 }, new[] { 3622, 15 }, new[] { 3626, 5 } } },
		// New Almekia: green trees, birches, flowering trees.
		{ 'A', new[] { new[] { 3614, 15 }, new[] { 3621, 10 }, new[] { 3622, 10 }, new[] { 957, 10 }, new[] { 9814, 6 }, new[] { 9813, 2 } } },
		// Leonia: white birch, cherry blossom, a few green trees. (The cypress ids are
		// pieces of a multi-tile tree and render as dark streaks on their own.)
		{ 'L', new[] { new[] { 957, 12 }, new[] { 9225, 6 }, new[] { 3614, 4 }, new[] { 3621, 3 } } },
		// Caerleon: junipers on the steppe.
		{ 'C', new[] { new[] { 22293, 10 }, new[] { 22294, 5 } } },
		// Iscalio: mostly dead trees, some dark firs.
		{ 'I', new[] { new[] { 3623, 10 }, new[] { 3624, 10 }, new[] { 3631, 8 }, new[] { 3632, 8 }, new[] { 3633, 8 }, new[] { 3634, 8 }, new[] { 3636, 6 }, new[] { 3616, 6 }, new[] { 3614, 4 } } },
	};
	// How wooded each region is: share of woodland, density inside woods, strays outside.
	// Woods are open groves (at most ~1 tile in 6), so a player can always walk through.
	static readonly Dictionary<char, double[]> Woods = new Dictionary<char, double[]> {
		{ 'N', new[] { 0.78, 0.10, 0.003 } },
		{ 'E', new[] { 0.72, 0.15, 0.005 } },
		{ 'A', new[] { 0.66, 0.17, 0.008 } },
		{ 'L', new[] { 0.70, 0.12, 0.006 } },
		{ 'C', new[] { 0.77, 0.08, 0.008 } },
		{ 'I', new[] { 0.60, 0.18, 0.010 } },
	};

	static uint Hash(int x, int y, uint salt) {
		uint h = (uint)(x * 374761393) ^ (uint)(y * 668265263) ^ (salt * 2246822519u);
		h = (h ^ (h >> 13)) * 1274126177u; return h ^ (h >> 16);
	}
	// Smooth value noise in 0..1 with features about `cell` tiles across.
	static double Noise(int x, int y, int cell, uint salt) {
		int cx = x / cell, cy = y / cell;
		double fx = (x % cell) / (double)cell, fy = (y % cell) / (double)cell;
		fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy);
		Func<int, int, double> l = (a, b) => (Hash(a, b, salt) & 0xFFFF) / 65535.0;
		double top = l(cx, cy) + (l(cx + 1, cy) - l(cx, cy)) * fx;
		double bottom = l(cx, cy + 1) + (l(cx + 1, cy + 1) - l(cx, cy + 1)) * fx;
		return top + (bottom - top) * fy;
	}
	static int Weighted(int[][] list, uint h) {
		int total = 0; foreach (var g in list) total += g[1];
		int r = (int)(h % (uint)total);
		foreach (var g in list) { if (r < g[1]) return g[0]; r -= g[1]; }
		return list[0][0];
	}

	// Lakes and rivers are our own design (the Domain map shows none). Positions are
	// in screenshot pixels, the frame continent-regions.ps1 reads (origin 160,25).
	// Every river starts in high ground or a lake and ends in the sea.
	static readonly double[][,] Rivers = {
		// Norgard: from the lake in the snowfields west to the coast.
		new double[,] { { 320, 140 }, { 305, 144 }, { 292, 148 }, { 280, 151 }, { 262, 154 } },
		// Esgares: the great river, from the hills north-east of the capital through the lake into the southern bay.
		new double[,] { { 455, 195 }, { 440, 215 }, { 425, 240 }, { 410, 258 }, { 392, 272 }, { 372, 290 }, { 360, 305 }, { 350, 318 }, { 342, 330 } },
		// New Almekia: from the hills on the Esgares border past the capital to the western coast.
		new double[,] { { 285, 215 }, { 270, 240 }, { 255, 262 }, { 240, 282 }, { 230, 292 }, { 215, 305 }, { 200, 312 }, { 175, 316 } },
		// Leonia: from the northern hills, bending round the east side of the capital, to the eastern coast.
		new double[,] { { 510, 160 }, { 530, 178 }, { 556, 192 }, { 574, 208 }, { 580, 235 }, { 582, 262 }, { 590, 282 }, { 602, 294 } },
	};
	static readonly double[] RiverWidth = { 3.5, 5, 4, 4 };   // tiles at scale 2; at scale 1 three quarters
	// Lakes as ellipses: centre x, y, radius x, y (screenshot pixels), tilt in degrees.
	static readonly double[][] Lakes = {
		new[] { 322.0, 140, 8, 4, -10 },   // Norgard: lake in the snowfields, source of its river
		new[] { 392.0, 272, 13, 6, 25 },   // Esgares: the great lake on the river
		new[] { 310.0, 388, 6, 3.5, 0 },   // Caerleon: watering lake for the herds
		new[] { 500.0, 385, 8, 5, -15 },   // Iscalio: the dark lake
	};
	const double Meander = 6;   // screenshot pixels of sideways drift, so rivers bend
	// Mountain ranges (rock, impassable), screenshot pixels, with their width in tiles.
	// Each only turns the given kingdom's land into mountain.
	static readonly double[][,] Ranges = {
		// Caerleon, north: ridge along the Esgares border.
		new double[,] { { 352, 343 }, { 370, 344 }, { 388, 347 }, { 405, 351 }, { 422, 358 } },
		// Caerleon, west: the spine of the western peninsula.
		new double[,] { { 222, 403 }, { 238, 398 }, { 255, 393 }, { 272, 389 }, { 286, 386 } },
		// Caerleon, east: a small massif in the eastern steppe.
		new double[,] { { 396, 371 }, { 405, 374 }, { 414, 378 } },
	};
	static readonly double[] RangeWidth = { 30, 24, 34 };   // tiles at scale 2, halved per step down
	static readonly char[] RangeKingdom = { 'C', 'C', 'C' };
	static double SegDist(double px, double py, double ax, double ay, double bx, double by) {
		double dx = bx - ax, dy = by - ay, t = ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy);
		t = Math.Max(0, Math.Min(1, t));
		double ex = ax + t * dx - px, ey = ay + t * dy - py; return Math.Sqrt(ex * ex + ey * ey);
	}
	static bool InLake(double sx, double sy, double[] l, double wobble) {
		double a = l[4] * Math.PI / 180, dx = sx - l[0], dy = sy - l[1];
		double u = (dx * Math.Cos(a) + dy * Math.Sin(a)) / l[2], v = (-dx * Math.Sin(a) + dy * Math.Cos(a)) / l[3];
		return u * u + v * v <= 1 + wobble;
	}
	public static void RaiseMountains(char[,] g, int scale) {
		int w = g.GetLength(0), h = g.GetLength(1);
		for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
			double sx = 160 + (x + 0.5) / scale, sy = 25 + (y + 0.5) / scale;
			for (int r = 0; r < Ranges.Length; r++) {
				if (g[x, y] != RangeKingdom[r]) continue;
				var p = Ranges[r];
				// Ragged flanks: the width swells and narrows along the range.
				double half = RangeWidth[r] * scale / 4 * (0.35 + 0.9 * Noise(x, y, 16, 41) + 0.35 * Noise(x, y, 5, 43));
				for (int i = 0; i + 1 < p.GetLength(0); i++)
					if (SegDist(sx, sy, p[i, 0], p[i, 1], p[i + 1, 0], p[i + 1, 1]) * scale <= half) { g[x, y] = 'M'; break; }
			}
		}
	}
	public static void CarveWater(char[,] g, int scale) {
		int w = g.GetLength(0), h = g.GetLength(1);
		for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
			if (g[x, y] == '.') continue;
			double sx = 160 + (x + 0.5) / scale, sy = 25 + (y + 0.5) / scale;
			bool lake = false;
			foreach (var l in Lakes) if (InLake(sx, sy, l, (Noise(x, y, 7, 5) - 0.5) * 0.5)) lake = true;
			if (lake) { g[x, y] = '.'; continue; }
			// Smoothly displaced sample point: the river lines bend instead of running straight.
			sx += (Noise(x, y, 70, 31) - 0.5) * 2 * Meander;
			sy += (Noise(x, y, 70, 37) - 0.5) * 2 * Meander;
			for (int r = 0; r < Rivers.Length; r++) {
				var p = Rivers[r];
				// A gentle wobble so the banks are not ruler-straight.
				double half = Math.Max(1.6, RiverWidth[r] * Math.Max(0.75, scale / 2.0) / 2 + (Noise(x, y, 9, 7) - 0.5) * 1.5);   // never narrower than 3 tiles
				for (int i = 0; i + 1 < p.GetLength(0); i++) {
					double d = SegDist(sx, sy, p[i, 0], p[i, 1], p[i + 1, 0], p[i + 1, 1]) * scale;
					if (d <= half) { g[x, y] = '.'; break; }
				}
				if (g[x, y] == '.') break;
			}
		}
	}

	// A tree for this tile, or 0. No trees next to water, so shores stay walkable.
	// How many floors a mountain tile rises: 1 everywhere on the range, 2 in its core
	// (at least 3 tiles from the foot). The client draws the raised floors as cliffs.
	static int Height(char[,] g, int x, int y) {
		if (g[x, y] != 'M') return 0;
		for (int dx = -3; dx <= 3; dx++) for (int dy = -3; dy <= 3; dy++) {
			int a = x + dx, b = y + dy;
			if (a < 0 || b < 0 || a >= g.GetLength(0) || b >= g.GetLength(1) || g[a, b] != 'M') return 1;
		}
		return 2;
	}
	static int Tree(char[,] g, int x, int y, int ax, int ay) {
		char k = g[x, y];
		if (k == 'M') return 0;   // mountains are raised floors, see Height
		if (!Trees.ContainsKey(k)) return 0;
		for (int dx = -2; dx <= 2; dx++) for (int dy = -2; dy <= 2; dy++) {
			int a = x + dx, b = y + dy;
			if (a < 0 || b < 0 || a >= g.GetLength(0) || b >= g.GetLength(1) || g[a, b] == '.') return 0;
		}
		var wd = Woods[k];
		double chance = Noise(ax, ay, 22, 3) > wd[0] ? wd[1] : wd[2];
		uint hh = Hash(ax, ay, 11);
		if ((hh & 0xFFFF) / 65535.0 >= chance) return 0;
		return Weighted(Trees[k], Hash(ax, ay, 12));
	}

	// Capitals (the double squares on the Domain map), screenshot pixels.
	public static readonly double[][] Capitals = {
		new[] { 413.0, 77 }, new[] { 403.0, 226 }, new[] { 556.0, 238 }, new[] { 227.0, 298 }, new[] { 299.0, 411 }, new[] { 530.0, 401 },
	};

	// Preview: one pixel per tile, ground colour per region, trees darker, capitals white.
	public static void Preview(char[,] g, string path, int baseX, int baseY, int scale) {
		var col = new Dictionary<char, int[]> {
			{ '.', new[] { 40, 80, 160 } }, { 'N', new[] { 235, 240, 245 } }, { 'E', new[] { 95, 140, 45 } }, { 'L', new[] { 140, 165, 125 } },
			{ 'A', new[] { 140, 185, 60 } }, { 'C', new[] { 150, 135, 95 } }, { 'I', new[] { 45, 75, 40 } }, { 'M', new[] { 105, 100, 95 } },
		};
		int w = g.GetLength(0), h = g.GetLength(1);
		using (var b = new System.Drawing.Bitmap(w, h)) {
			for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
				var c = col[g[x, y]];
				double f = Tree(g, x, y, baseX + x, baseY + y) != 0 ? 0.55 : 1.0;
				List<int> st;
				if (Over.TryGetValue(Key(baseX + x, baseY + y, 7), out st)) {
					f = 1.0;
					bool grass = false; foreach (var gr in Grounds['L']) if (gr[0] == st[0]) grass = true;
					if (!grass) c = st.Count > 1 ? new[] { 120, 120, 135 } : new[] { 225, 225, 220 };
				}
				b.SetPixel(x, y, System.Drawing.Color.FromArgb((int)(c[0] * f), (int)(c[1] * f), (int)(c[2] * f)));
			}
			foreach (var cap in Capitals) {
				int cx = (int)((cap[0] - 160) * scale), cy = (int)((cap[1] - 25) * scale);
				for (int dx = -5; dx <= 5; dx++) for (int dy = -5; dy <= 5; dy++)
					if (Math.Max(Math.Abs(dx), Math.Abs(dy)) >= 4 && cx + dx >= 0 && cy + dy >= 0 && cx + dx < w && cy + dy < h)
						b.SetPixel(cx + dx, cy + dy, System.Drawing.Color.White);
			}
			b.Save(path);
		}
	}

	static int Pick(char k, int x, int y) {
		var list = Grounds[k];
		int total = 0; foreach (var g in list) total += g[1];
		uint h = (uint)(x * 73856093) ^ (uint)(y * 19349663); h ^= h >> 13; h *= 0x5bd1e995; h ^= h >> 15;
		int r = (int)(h % (uint)total);
		foreach (var g in list) { if (r < g[1]) return g[0]; r -= g[1]; }
		return list[0][0];
	}

	public static char[,] Load(string path, int scale) {
		var lines = File.ReadAllLines(path);
		int h = lines.Length, w = lines[0].Length;
		var g = new char[w * scale, h * scale];
		for (int x = 0; x < w * scale; x++) for (int y = 0; y < h * scale; y++) g[x, y] = lines[y / scale][x / scale];
		// Smooth the stair steps left by the scaling.
		for (int pass = 0; pass < 2; pass++) {
			var o = (char[,])g.Clone();
			for (int x = 1; x < w * scale - 1; x++) for (int y = 1; y < h * scale - 1; y++) {
				var n = new Dictionary<char, int>();
				for (int dx = -1; dx <= 1; dx++) for (int dy = -1; dy <= 1; dy++) { char c = g[x + dx, y + dy]; n[c] = n.ContainsKey(c) ? n[c] + 1 : 1; }
				char best = g[x, y]; foreach (var kv in n) if (kv.Value > n[best]) best = kv.Key;
				o[x, y] = best;
			}
			g = o;
		}
		return g;
	}

	static MemoryStream ms;
	static void Raw(byte b) { ms.WriteByte(b); }
	static void Emit(byte b) { if (b >= 0xFD) ms.WriteByte(0xFD); ms.WriteByte(b); }
	static void U16(int v) { Emit((byte)(v & 0xFF)); Emit((byte)((v >> 8) & 0xFF)); }
	static void U32(long v) { for (int i = 0; i < 4; i++) Emit((byte)((v >> (8 * i)) & 0xFF)); }
	static void Str(string s) { var b = System.Text.Encoding.ASCII.GetBytes(s); U16(b.Length); foreach (var x in b) Emit(x); }
	static void Start(byte t) { Raw(0xFE); Emit(t); }
	static void End() { Raw(0xFF); }

	// Returns the number of tiles written.
	public static int Write(char[,] g, string path, int baseX, int baseY, int seaMargin, string name) {
		int w = g.GetLength(0), h = g.GetLength(1);
		// Distance to land, to keep only a band of sea around the coast.
		var near = new bool[w, h];
		for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
			if (g[x, y] == '.') continue;
			for (int dx = -seaMargin; dx <= seaMargin; dx++) for (int dy = -seaMargin; dy <= seaMargin; dy++) {
				int a = x + dx, b = y + dy;
				if (a >= 0 && b >= 0 && a < w && b < h) near[a, b] = true;
			}
		}
		// Tile areas keyed by floor and 256x256 block.
		var areas = new SortedDictionary<long, List<int[]>>();
		Action<int, int, int, List<int>> put = (ax, ay, z, stack) => {
			long key = (long)z * 4294967296L + (long)(ax & ~0xFF) * 65536L + (long)(ay & ~0xFF);
			if (!areas.ContainsKey(key)) areas[key] = new List<int[]>();
			var t = new List<int> { ax, ay }; t.AddRange(stack);
			areas[key].Add(t.ToArray());
		};
		Action<int, int, int, int, int> add = (ax, ay, z, ground, item) => {
			var stack = new List<int> { ground }; if (item != 0) stack.Add(item);
			put(ax, ay, z, stack);
		};
		var stamped = new HashSet<long>();
		int count = 0;
		for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
			if (!near[x, y]) continue;
			int ax = baseX + x, ay = baseY + y;
			long k7 = Key(ax, ay, 7);
			if (Over.ContainsKey(k7)) { put(ax, ay, 7, Over[k7]); stamped.Add(k7); }
			else add(ax, ay, 7, Pick(g[x, y], ax, ay), Tree(g, x, y, ax, ay));
			int height = Height(g, x, y);
			for (int f = 1; f <= height; f++) add(ax, ay, 7 - f, 1128, 0);
			count++;
		}
		// City tiles on other floors, or outside the coastal band.
		foreach (var kv in Over) {
			if (stamped.Contains(kv.Key)) continue;
			int z = (int)(kv.Key / 4294967296L); long rest = kv.Key % 4294967296L;
			put((int)(rest / 65536L), (int)(rest % 65536L), z, kv.Value);
		}
		ms = new MemoryStream();
		ms.Write(new byte[] { 0, 0, 0, 0 }, 0, 4);
		Start(0); U32(2); U16(35143); U16(34812); U32(3); U32(62);
		Start(2);
		Emit(0x01); Str("Forsena continent base terrain (tools/map/make-continent.ps1). Edit by hand from here.");
		Emit(0x0B); Str(name + "-monster.xml");
		Emit(0x17); Str(name + "-npc.xml");
		Emit(0x0D); Str(name + "-house.xml");
		Emit(0x18); Str(name + "-zones.xml");
		foreach (var kv in areas) {
			int z = (int)(kv.Key / 4294967296L);
			long rest = kv.Key % 4294967296L;
			int bx = (int)(rest / 65536L), by = (int)(rest % 65536L);
			Start(4); U16(bx); U16(by); Emit((byte)z);
			foreach (var t in kv.Value) {
				Start(5); Emit((byte)(t[0] - bx)); Emit((byte)(t[1] - by)); Emit(0x09); U16(t[2]);
				for (int i = 3; i < t.Length; i++) { Start(6); U16(t[i]); End(); }
				End();
			}
			End();
		}
		Start(12); End();   // towns: added in the editor with the cities
		Start(15); End();   // waypoints
		End();              // map data
		End();              // root
		File.WriteAllBytes(path, ms.ToArray());
		return count;
	}
}
'@
$grid = [Continent]::Load((Resolve-Path $Regions), $Scale)
[Continent]::RaiseMountains($grid, $Scale)
[Continent]::CarveWater($grid, $Scale)
. (Join-Path $PSScriptRoot 'city-kit.ps1')
foreach ($city in Get-ChildItem (Join-Path $PSScriptRoot 'cities') -Filter *.ps1) { . $city.FullName }
$name = [IO.Path]::GetFileNameWithoutExtension($Out)
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
$n = [Continent]::Write($grid, $Out, $BaseX, $BaseY, $SeaMargin, $name)
# Spawns the cities asked for (Spawn in city-kit.ps1). The map editor keeps them
# when it saves, so they travel with the map like the island's do.
$sp = New-Object System.Text.StringBuilder
[void]$sp.AppendLine('<?xml version="1.0"?>').AppendLine('<monsters>')
foreach ($s in $script:Spawns) {
	[void]$sp.AppendLine(("`t<monster centerx=`"{0}`" centery=`"{1}`" centerz=`"{2}`" radius=`"{3}`">" -f $s.X, $s.Y, $s.Z, $s.R))
	# one creature per tile: spread them around the centre
	$offs = @(@(0, 0), @(1, -1), @(-1, 1), @(1, 1), @(-1, -1), @(2, 0), @(-2, 0))
	for ($i = 0; $i -lt $s.Names.Count; $i++) {
		$o = $offs[$i % $offs.Count]
		[void]$sp.AppendLine(("`t`t<monster name=`"{0}`" x=`"{1}`" y=`"{2}`" z=`"{3}`" spawntime=`"120`" />" -f $s.Names[$i], $o[0], $o[1], $s.Z))
	}
	[void]$sp.AppendLine("`t</monster>")
}
[void]$sp.AppendLine('</monsters>')
[IO.File]::WriteAllText((Join-Path (Split-Path $Out) "$name-monster.xml"), $sp.ToString())
[Continent]::Preview($grid, [IO.Path]::ChangeExtension($Out, '.png'), $BaseX, $BaseY, $Scale)
"{0} tiles, {1}x{2}, top-left {3},{4},7 -> {5} ({6:N1} MB)" -f $n, $grid.GetLength(0), $grid.GetLength(1), $BaseX, $BaseY, $Out, ((Get-Item $Out).Length / 1MB)
