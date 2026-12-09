#!/usr/bin/env osascript -l JavaScript
// Scorre con la rotella del mouse nel punto (x, y) dello screenshot di screen_snap.py
// (larghezza 1600). Uso:  osascript -l JavaScript scripts/mac_scroll.js X Y RIGHE
// RIGHE negative = scorri verso il basso (come la rotella).
ObjC.import('CoreGraphics');
ObjC.import('AppKit');

function run(argv) {
  const sx = parseFloat(argv[0] || '900');
  const sy = parseFloat(argv[1] || '700');
  const lines = parseInt(argv[2] || '-10', 10);

  // Gli screenshot sono ridimensionati a 1600 px di larghezza: riporta ai punti dello schermo.
  const frame = $.NSScreen.mainScreen.frame;
  const scale = frame.size.width / 1600;
  const pt = $.CGPointMake(sx * scale, sy * scale);

  const move = $.CGEventCreateMouseEvent(null, $.kCGEventMouseMoved, pt, 0);
  $.CGEventPost($.kCGHIDEventTap, move);
  delay(0.15);
  const wheel = $.CGEventCreateScrollWheelEvent(null, $.kCGScrollEventUnitLine, 1, lines);
  $.CGEventPost($.kCGHIDEventTap, wheel);
  return 'scroll ' + lines + ' a (' + Math.round(pt.x) + ',' + Math.round(pt.y) + ')';
}
