# Reads the Brigandine "Domain" map screenshot and writes a region grid for the
# continent: one character per tile, '.' sea, N Norgard, E Esgares, L Leonia,
# A New Almekia, C Caerleon, I Iscalio. Also writes a preview PNG in the clean
# kingdom colours so the result can be compared with the screenshot by eye.
#
# The screenshot is game art and stays out of the repository; pass its path.
# Scale: one screenshot pixel becomes $Scale x $Scale tiles.
param(
	[Parameter(Mandatory)] [string]$Image,
	[string]$OutDir = (Join-Path $env:TEMP 'forsena-continent'),
	[int]$Scale = 1
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
public static class Regions {
	// Kingdom colours as they appear on the screenshot (flat land and mountain icons).
	static readonly int[,] Refs = {
		// r, g, b, class
		{175, 180, 250, 1}, {150, 150, 250, 1}, {130, 130, 220, 1},   // Norgard (periwinkle)
		{193, 165, 196, 2}, {165, 135, 170, 2}, {140, 110, 150, 2},   // Esgares (lavender)
		{160, 200, 200, 3}, {188, 217, 209, 3}, {135, 170, 175, 3},   // Leonia (light blue)
		{208, 113,  77, 4}, {230, 130,  90, 4}, {175,  95,  70, 4},   // New Almekia (orange red)
		{160, 206, 120, 5}, {130, 180, 100, 5}, {185, 225, 140, 5},   // Caerleon (green)
		{231, 209, 107, 6}, {209, 185,  91, 6}, {245, 225, 130, 6},   // Iscalio (yellow)
		{163, 145, 103, 0}, {144, 128,  99, 0}, {175, 158, 118, 0},   // parchment = sea
	};
	public static byte[,] Classify(Bitmap b, int x0, int y0, int w, int h) {
		var c = new byte[w, h];
		for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
			Color p = b.GetPixel(x0 + x, y0 + y);
			int bright = p.R + p.G + p.B;
			bool white = p.R > 225 && p.G > 225 && p.B > 225;
			if (bright < 300 || white) { c[x, y] = 255; continue; }   // coast shading, lines, castle marks: decide later
			int best = 255; long bestD = long.MaxValue;
			for (int i = 0; i < Refs.GetLength(0); i++) {
				long dr = p.R - Refs[i, 0], dg = p.G - Refs[i, 1], db = p.B - Refs[i, 2];
				long d = dr * dr + dg * dg + db * db;
				if (d < bestD) { bestD = d; best = Refs[i, 3]; }
			}
			c[x, y] = bestD < 2500 ? (byte)best : (byte)255;
		}
		return c;
	}
	// Undecided pixels and specks take the most common class around them.
	public static byte[,] Majority(byte[,] c, int r, bool all) {
		int w = c.GetLength(0), h = c.GetLength(1);
		var o = new byte[w, h];
		for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
			if (!all && c[x, y] != 255) { o[x, y] = c[x, y]; continue; }
			var n = new int[7];
			for (int dx = -r; dx <= r; dx++) for (int dy = -r; dy <= r; dy++) {
				int a = x + dx, bb = y + dy;
				if (a < 0 || bb < 0 || a >= w || bb >= h) { n[0]++; continue; }
				if (c[a, bb] != 255) n[c[a, bb]]++;
			}
			int best = 0; for (int i = 1; i < 7; i++) if (n[i] > n[best]) best = i;
			o[x, y] = n[best] == 0 ? (byte)255 : (byte)best;   // nothing known nearby yet: wait for the next pass
		}
		return o;
	}
	// Thin lines (coast shading read as a kingdom) and small islands of one class
	// inside another (castle marks, specks) become undecided and are filled in
	// from their surroundings.
	public static byte[,] Clean(byte[,] c, int minArea) {
		int w = c.GetLength(0), h = c.GetLength(1);
		var o = (byte[,])c.Clone();
		for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
			int same = 0;
			for (int dx = -2; dx <= 2; dx++) for (int dy = -2; dy <= 2; dy++) {
				int a = x + dx, b = y + dy;
				if (a >= 0 && b >= 0 && a < w && b < h && c[a, b] == c[x, y]) same++;
			}
			if (same < 9) o[x, y] = 255;
		}
		var seen = new bool[w, h];
		var stack = new System.Collections.Generic.Stack<int>();
		var part = new System.Collections.Generic.List<int>();
		for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) {
			if (seen[x, y] || o[x, y] == 255) continue;
			byte k = o[x, y]; part.Clear(); stack.Push(x * h + y); seen[x, y] = true;
			while (stack.Count > 0) {
				int p = stack.Pop(); part.Add(p); int px = p / h, py = p % h;
				int[] nx = { px + 1, px - 1, px, px }, ny = { py, py, py + 1, py - 1 };
				for (int i = 0; i < 4; i++) {
					if (nx[i] < 0 || ny[i] < 0 || nx[i] >= w || ny[i] >= h || seen[nx[i], ny[i]] || o[nx[i], ny[i]] != k) continue;
					seen[nx[i], ny[i]] = true; stack.Push(nx[i] * h + ny[i]);
				}
			}
			if (part.Count < minArea) foreach (int p in part) o[p / h, p % h] = 255;
		}
		for (int pass = 0; pass < 20; pass++) {
			bool any = false;
			for (int x = 0; x < w && !any; x++) for (int y = 0; y < h; y++) if (o[x, y] == 255) { any = true; break; }
			if (!any) break;
			o = Majority(o, 2, false);
		}
		return o;
	}
	public static void SeaBox(byte[,] c, int x0, int y0, int l, int t, int r, int b) {
		for (int x = l; x < r; x++) for (int y = t; y < b; y++) {
			int a = x - x0, bb = y - y0;
			if (a >= 0 && bb >= 0 && a < c.GetLength(0) && bb < c.GetLength(1)) c[a, bb] = 0;
		}
	}
	public static string ToText(byte[,] c, int scale) {
		const string letters = ".NELACI";
		int w = c.GetLength(0), h = c.GetLength(1);
		var sb = new System.Text.StringBuilder();
		for (int y = 0; y < h * scale; y++) {
			for (int x = 0; x < w * scale; x++) sb.Append(letters[c[x / scale, y / scale]]);
			sb.Append('\n');
		}
		return sb.ToString();
	}
	public static void Preview(byte[,] c, string path) {
		string[] colours = { "#20406a", "#9fa8f5", "#a77bb8", "#a8e0e8", "#e8603a", "#6cc24a", "#f2d23c" };
		int w = c.GetLength(0), h = c.GetLength(1);
		using (var b = new Bitmap(w, h)) {
			for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) b.SetPixel(x, y, ColorTranslator.FromHtml(colours[c[x, y]]));
			b.Save(path);
		}
	}
}
'@

# The map sits inside a frame; everything outside it, plus the two UI overlays
# drawn on top of the parchment, is sea.
$x0 = 160; $y0 = 25; $w = 480; $h = 445
$bmp = [System.Drawing.Bitmap]::FromFile((Resolve-Path $Image))
$grid = [Regions]::Classify($bmp, $x0, $y0, $w, $h)
$bmp.Dispose()
foreach ($box in @(@(535, 35, 640, 90), @(365, 445, 440, 470), @(160, 25, 320, 75))) {
	[Regions]::SeaBox($grid, $x0, $y0, $box[0], $box[1], $box[2], $box[3])
}
for ($i = 0; $i -lt 3; $i++) { $grid = [Regions]::Majority($grid, 2, $false) }
$grid = [Regions]::Majority($grid, 2, $true)
$grid = [Regions]::Clean($grid, 400)

New-Item -ItemType Directory -Force $OutDir | Out-Null
$text = [Regions]::ToText($grid, $Scale)
[IO.File]::WriteAllText((Join-Path $OutDir 'regions.txt'), $text)
[Regions]::Preview($grid, (Join-Path $OutDir 'regions-preview.png'))
$text.ToCharArray() | Where-Object { $_ -ne "`n" } | Group-Object | Sort-Object Name | ForEach-Object { "{0} {1}" -f $_.Name, $_.Count }
