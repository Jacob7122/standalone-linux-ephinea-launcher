"""Draws the AppImage's own icon: a rune ring with a photon blade."""
import sys
from math import cos, pi, sin
import cairo
S = 256
s = cairo.ImageSurface(cairo.FORMAT_ARGB32, S, S)
c = cairo.Context(s)
c.translate(S / 2, S / 2)
g = cairo.RadialGradient(0, 0, 0, 0, 0, 122)
for stop, rgb in ((0, (.05, .42, .62)), (.6, (.02, .16, .32)), (1, (.01, .05, .14))):
    g.add_color_stop_rgb(stop, *rgb)
c.arc(0, 0, 122, 0, 2 * pi)
c.set_source(g)
c.fill()
for r, w, a in ((118, 6, 1), (88, 3, .8)):
    c.arc(0, 0, r, 0, 2 * pi)
    c.set_line_width(w)
    c.set_source_rgba(.45, .92, 1, a)
    c.stroke()
c.set_line_width(5)
c.set_source_rgba(.45, .92, 1, .85)
for i in range(18):                     # marks in the ring
    c.save()
    c.rotate(i * pi / 9)
    c.translate(0, -103)
    c.move_to(-6, 7)
    c.line_to(-6, -7)
    c.line_to(6, -7 if i % 3 else 7)
    if i % 2:
        c.line_to(6, 7)
    c.stroke()
    c.restore()
c.rotate(pi / 4)
c.set_line_cap(cairo.LINE_CAP_ROUND)
for w, rgba in ((34, (1, .5, .1, .25)), (22, (1, .6, .15, .55)), (10, (1, .95, .8, 1))):
    c.move_to(0, 28)
    c.line_to(0, -76)
    c.set_line_width(w)
    c.set_source_rgba(*rgba)
    c.stroke()
for w, rgb in ((20, (.02, .08, .16)), (13, (.75, .88, .95))):
    c.move_to(0, 44)
    c.line_to(0, 78)
    c.set_line_width(w)
    c.set_source_rgb(*rgb)
    c.stroke()
s.write_to_png(sys.argv[1])
