#!/usr/bin/env osascript -l JavaScript
// Click sinistro nel punto (x, y) dello screenshot di screen_snap.py (larghezza 1600).
// Uso:  osascript -l JavaScript scripts/mac_click.js X Y
ObjC.import('CoreGraphics');
ObjC.import('AppKit');

function run(argv) {
  const sx = parseFloat(argv[0]);
  const sy = parseFloat(argv[1]);
  const frame = $.NSScreen.mainScreen.frame;
  const scale = frame.size.width / 1600;
  const pt = $.CGPointMake(sx * scale, sy * scale);
  const down = $.CGEventCreateMouseEvent(null, $.kCGEventLeftMouseDown, pt, $.kCGMouseButtonLeft);
  const up = $.CGEventCreateMouseEvent(null, $.kCGEventLeftMouseUp, pt, $.kCGMouseButtonLeft);
  $.CGEventPost($.kCGHIDEventTap, down);
  delay(0.05);
  $.CGEventPost($.kCGHIDEventTap, up);
  return 'click (' + Math.round(pt.x) + ',' + Math.round(pt.y) + ')';
}
