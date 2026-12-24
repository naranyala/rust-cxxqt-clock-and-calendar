import QtQuick 2.15

Item {
    id: root

    property int hour: 0
    property int minute: 0
    property int second: 0
    property int day: 1
    property bool showSeconds: true
    property int styleIndex: 0
    property var palette: ({})

    onHourChanged: canvas.requestPaint()
    onMinuteChanged: canvas.requestPaint()
    onSecondChanged: canvas.requestPaint()
    onDayChanged: canvas.requestPaint()
    onShowSecondsChanged: canvas.requestPaint()
    onStyleIndexChanged: canvas.requestPaint()
    onPaletteChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    Component.onCompleted: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        function alpha(hex, a) {
            if (!hex || typeof hex !== "string" || hex.charAt(0) !== "#" || hex.length !== 7) {
                return "rgba(255,255,255," + a + ")";
            }
            var r = parseInt(hex.slice(1, 3), 16);
            var g = parseInt(hex.slice(3, 5), 16);
            var b = parseInt(hex.slice(5, 7), 16);
            return "rgba(" + r + "," + g + "," + b + "," + a + ")";
        }

        function drawHand(ctx, cx, cy, angleRad, length, tailLen, width, color) {
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(angleRad);
            ctx.beginPath();
            ctx.moveTo(0, tailLen);
            ctx.lineTo(0, -length);
            ctx.strokeStyle = color;
            ctx.lineWidth = width;
            ctx.lineCap = "round";
            ctx.stroke();
            ctx.restore();
        }

        function drawTaperedHand(ctx, cx, cy, angleRad, length, tailLen, baseW, tipW, color) {
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(angleRad);
            ctx.beginPath();
            ctx.moveTo(-baseW * 0.5, tailLen);
            ctx.lineTo(baseW * 0.5, tailLen);
            ctx.lineTo(tipW * 0.5, -length);
            ctx.lineTo(0, -length - baseW * 0.45);
            ctx.lineTo(-tipW * 0.5, -length);
            ctx.closePath();
            ctx.fillStyle = color;
            ctx.fill();
            ctx.restore();
        }

        function drawDiamondHand(ctx, cx, cy, angleRad, length, tailLen, maxW, color) {
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(angleRad);
            ctx.beginPath();
            ctx.moveTo(0, tailLen);
            ctx.lineTo(maxW * 0.5, -length * 0.68);
            ctx.lineTo(0, -length);
            ctx.lineTo(-maxW * 0.5, -length * 0.68);
            ctx.closePath();
            ctx.fillStyle = color;
            ctx.fill();
            ctx.restore();
        }

        function drawCenterCap(ctx, cx, cy, outerR, innerR, outerColor, innerColor) {
            ctx.beginPath();
            ctx.arc(cx, cy, outerR, 0, Math.PI * 2);
            ctx.fillStyle = outerColor;
            ctx.fill();
            if (innerR > 0) {
                ctx.beginPath();
                ctx.arc(cx, cy, innerR, 0, Math.PI * 2);
                ctx.fillStyle = innerColor;
                ctx.fill();
            }
        }

        function drawSquircle(ctx, cx, cy, halfSize, cornerR) {
            var x = cx - halfSize;
            var y = cy - halfSize;
            var w = halfSize * 2;
            var r = Math.min(cornerR, halfSize);
            ctx.beginPath();
            ctx.moveTo(x + r, y);
            ctx.lineTo(x + w - r, y);
            ctx.quadraticCurveTo(x + w, y, x + w, y + r);
            ctx.lineTo(x + w, y + w - r);
            ctx.quadraticCurveTo(x + w, y + w, x + w - r, y + w);
            ctx.lineTo(x + r, y + w);
            ctx.quadraticCurveTo(x, y + w, x, y + w - r);
            ctx.lineTo(x, y + r);
            ctx.quadraticCurveTo(x, y, x + r, y);
            ctx.closePath();
        }

        function drawGear(ctx, cx, cy, outerR, innerR, teeth, rotAngle, strokeColor, fillColor) {
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(rotAngle);
            ctx.beginPath();
            var step = (Math.PI * 2) / teeth;
            for (var i = 0; i < teeth; i++) {
                var a0 = i * step;
                var a1 = a0 + step * 0.22;
                var a2 = a0 + step * 0.45;
                var a3 = a0 + step * 0.72;
                if (i === 0) {
                    ctx.moveTo(Math.cos(a0) * innerR, Math.sin(a0) * innerR);
                } else {
                    ctx.lineTo(Math.cos(a0) * innerR, Math.sin(a0) * innerR);
                }
                ctx.lineTo(Math.cos(a1) * outerR, Math.sin(a1) * outerR);
                ctx.lineTo(Math.cos(a2) * outerR, Math.sin(a2) * outerR);
                ctx.lineTo(Math.cos(a3) * innerR, Math.sin(a3) * innerR);
            }
            ctx.closePath();
            ctx.fillStyle = fillColor;
            ctx.fill();
            ctx.lineWidth = 1;
            ctx.strokeStyle = strokeColor;
            ctx.stroke();

            // Cutout spokes look
            var holeR = innerR * 0.56;
            ctx.beginPath();
            ctx.arc(0, 0, holeR, 0, Math.PI * 2);
            ctx.strokeStyle = strokeColor;
            ctx.lineWidth = 1;
            ctx.stroke();
            for (var s = 0; s < 4; s++) {
                var sa = (s / 4) * Math.PI * 2;
                ctx.beginPath();
                ctx.moveTo(0, 0);
                ctx.lineTo(Math.cos(sa) * holeR, Math.sin(sa) * holeR);
                ctx.stroke();
            }
            ctx.beginPath();
            ctx.arc(0, 0, innerR * 0.16, 0, Math.PI * 2);
            ctx.fillStyle = strokeColor;
            ctx.fill();
            ctx.restore();
        }

        function drawDauphineHand(ctx, cx, cy, angleRad, length, tailLen, halfW, lightColor, darkColor) {
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(angleRad);
            // Left bright facet
            ctx.beginPath();
            ctx.moveTo(0, tailLen);
            ctx.lineTo(-halfW, 0);
            ctx.lineTo(0, -length);
            ctx.closePath();
            ctx.fillStyle = lightColor;
            ctx.fill();
            // Right shaded facet
            ctx.beginPath();
            ctx.moveTo(0, tailLen);
            ctx.lineTo(halfW, 0);
            ctx.lineTo(0, -length);
            ctx.closePath();
            ctx.fillStyle = darkColor;
            ctx.fill();
            ctx.restore();
        }

        function drawSkeletonHand(ctx, cx, cy, angleRad, length, tailLen, baseW, color) {
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(angleRad);
            ctx.beginPath();
            ctx.moveTo(-baseW * 0.5, tailLen);
            ctx.lineTo(baseW * 0.5, tailLen);
            ctx.lineTo(baseW * 0.35, -length * 0.72);
            ctx.lineTo(0, -length);
            ctx.lineTo(-baseW * 0.35, -length * 0.72);
            ctx.closePath();
            ctx.strokeStyle = color;
            ctx.lineWidth = Math.max(1.8, baseW * 0.24);
            ctx.lineJoin = "round";
            ctx.stroke();
            ctx.restore();
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();

            var w = width;
            var h = height;
            if (w < 20 || h < 20 || !root.palette || !root.palette.face) {
                return;
            }

            var p = root.palette;
            var cx = w / 2;
            var cy = h / 2;
            var R = Math.min(w, h) * 0.46;

            var sec = root.second;
            var min = root.minute + (root.showSeconds ? sec / 60 : 0);
            var hr = (root.hour % 12) + min / 60;

            var hrAngle = (hr / 12) * Math.PI * 2;
            var minAngle = (min / 60) * Math.PI * 2;
            var secAngle = (sec / 60) * Math.PI * 2;

            var style = root.styleIndex;

            if (style === 1) {
                // === MINIMAL (Scandinavian Bauhaus) ===
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = Math.max(1.5, R * 0.018);
                ctx.strokeStyle = alpha(p.border, 0.9);
                ctx.stroke();

                // 4 cardinal batons + 8 small hour dots
                for (var i = 0; i < 12; i++) {
                    var a = (i / 12) * Math.PI * 2 - Math.PI / 2;
                    if (i % 3 === 0) {
                        var rOut = R * 0.87;
                        var rIn = R * 0.72;
                        ctx.beginPath();
                        ctx.moveTo(cx + Math.cos(a) * rIn, cy + Math.sin(a) * rIn);
                        ctx.lineTo(cx + Math.cos(a) * rOut, cy + Math.sin(a) * rOut);
                        ctx.strokeStyle = p.markStrong;
                        ctx.lineWidth = Math.max(2, R * 0.028);
                        ctx.lineCap = "round";
                        ctx.stroke();
                    } else {
                        var rd = R * 0.82;
                        ctx.beginPath();
                        ctx.arc(cx + Math.cos(a) * rd, cy + Math.sin(a) * rd, Math.max(1.6, R * 0.018), 0, Math.PI * 2);
                        ctx.fillStyle = p.mark;
                        ctx.fill();
                    }
                }

                drawHand(ctx, cx, cy, hrAngle, R * 0.48, R * 0.08, Math.max(3, R * 0.042), p.hourHand);
                drawHand(ctx, cx, cy, minAngle, R * 0.72, R * 0.1, Math.max(2, R * 0.026), p.minuteHand);
                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.8, R * 0.16, Math.max(1.2, R * 0.012), p.secondHand);
                }
                drawCenterCap(ctx, cx, cy, Math.max(3.5, R * 0.042), 0,
                    root.showSeconds ? p.secondHand : p.minuteHand, p.face);

            } else if (style === 2) {
                // === ROMAN (Heritage timepiece) ===
                var romans = ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"];

                // Outer bezel
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = Math.max(2, R * 0.03);
                ctx.strokeStyle = p.faceBorder;
                ctx.stroke();

                // Railway track outer & inner rings
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.9, 0, Math.PI * 2);
                ctx.lineWidth = 1;
                ctx.strokeStyle = alpha(p.mark, 0.55);
                ctx.stroke();

                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.82, 0, Math.PI * 2);
                ctx.strokeStyle = alpha(p.mark, 0.55);
                ctx.stroke();

                // Inner medallion ring
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.44, 0, Math.PI * 2);
                ctx.strokeStyle = alpha(p.border, 0.85);
                ctx.stroke();

                // 60 railway minute ticks
                for (var t = 0; t < 60; t++) {
                    var ta = (t / 60) * Math.PI * 2 - Math.PI / 2;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(ta) * R * 0.82, cy + Math.sin(ta) * R * 0.82);
                    ctx.lineTo(cx + Math.cos(ta) * R * 0.9, cy + Math.sin(ta) * R * 0.9);
                    ctx.strokeStyle = (t % 5 === 0) ? p.markStrong : alpha(p.mark, 0.55);
                    ctx.lineWidth = (t % 5 === 0) ? Math.max(1.8, R * 0.02) : 1;
                    ctx.stroke();
                }

                // Roman numerals
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                var rFont = Math.max(8, Math.round(R * 0.145));
                ctx.font = "bold " + rFont + "px Georgia, serif";
                for (var rIdx = 0; rIdx < 12; rIdx++) {
                    var ra = (rIdx / 12) * Math.PI * 2 - Math.PI / 2;
                    var rr = R * 0.67;
                    ctx.fillStyle = (rIdx % 3 === 0) ? p.markStrong : p.text;
                    ctx.fillText(romans[rIdx], cx + Math.cos(ra) * rr, cy + Math.sin(ra) * rr);
                }

                drawDiamondHand(ctx, cx, cy, hrAngle, R * 0.48, R * 0.12, Math.max(6, R * 0.095), p.hourHand);
                drawDiamondHand(ctx, cx, cy, minAngle, R * 0.72, R * 0.14, Math.max(4.5, R * 0.068), p.minuteHand);
                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.81, R * 0.2, Math.max(1.2, R * 0.013), p.secondHand);
                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(secAngle);
                    ctx.beginPath();
                    ctx.arc(0, R * 0.14, Math.max(2.5, R * 0.032), 0, Math.PI * 2);
                    ctx.fillStyle = p.face;
                    ctx.fill();
                    ctx.lineWidth = Math.max(1.2, R * 0.014);
                    ctx.strokeStyle = p.secondHand;
                    ctx.stroke();
                    ctx.restore();
                }
                drawCenterCap(ctx, cx, cy, Math.max(4, R * 0.055), Math.max(1.8, R * 0.022), p.accent, p.face);

            } else if (style === 3) {
                // === CHRONO (Pilot / Chronograph with live date window) ===
                // Outer thick bezel
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = Math.max(3, R * 0.045);
                ctx.strokeStyle = p.faceBorder;
                ctx.stroke();

                // Inner dark ring
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.8, 0, Math.PI * 2);
                ctx.fillStyle = alpha(p.panel, 0.55);
                ctx.fill();

                // Subtle bezel numerals 05..60
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                var bFont = Math.max(7, Math.round(R * 0.1));
                ctx.font = "bold " + bFont + "px Consolas, monospace";
                for (var m = 0; m < 12; m++) {
                    var ma = (m / 12) * Math.PI * 2 - Math.PI / 2;
                    var label = m === 0 ? "60" : (m * 5 < 10 ? "0" + (m * 5) : "" + (m * 5));
                    ctx.fillStyle = (m % 3 === 0) ? p.accent : p.muted;
                    ctx.fillText(label, cx + Math.cos(ma) * R * 0.88, cy + Math.sin(ma) * R * 0.88);
                }

                // Precision 60 ticks
                for (var ct = 0; ct < 60; ct++) {
                    var ca = (ct / 60) * Math.PI * 2 - Math.PI / 2;
                    var major = (ct % 5 === 0);
                    var cardinal = (ct % 15 === 0);
                    var r1 = R * 0.77;
                    var r2 = cardinal ? R * 0.62 : (major ? R * 0.67 : R * 0.73);
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(ca) * r2, cy + Math.sin(ca) * r2);
                    ctx.lineTo(cx + Math.cos(ca) * r1, cy + Math.sin(ca) * r1);
                    ctx.strokeStyle = cardinal ? p.accent : (major ? p.markStrong : alpha(p.mark, 0.5));
                    ctx.lineWidth = cardinal ? Math.max(3, R * 0.04) : (major ? Math.max(2, R * 0.025) : 1);
                    ctx.lineCap = "butt";
                    ctx.stroke();
                }

                // Subtle center ring
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.34, 0, Math.PI * 2);
                ctx.lineWidth = 1;
                ctx.strokeStyle = alpha(p.border, 0.9);
                ctx.stroke();

                // Date window at 3 o'clock
                var dw = R * 0.24;
                var dh = R * 0.17;
                var dx = cx + R * 0.38 - dw / 2;
                var dy = cy - dh / 2;
                ctx.fillStyle = p.calendarCell;
                ctx.strokeStyle = p.accent;
                ctx.lineWidth = 1;
                ctx.fillRect(dx, dy, dw, dh);
                ctx.strokeRect(dx, dy, dw, dh);
                ctx.fillStyle = p.text;
                ctx.font = "bold " + Math.max(8, Math.round(R * 0.11)) + "px Consolas, monospace";
                ctx.fillText(root.day < 10 ? "0" + root.day : "" + root.day, dx + dw / 2, dy + dh / 2 + 0.5);

                // Broad pilot hands with luminous center stripe
                drawHand(ctx, cx, cy, hrAngle, R * 0.49, R * 0.1, Math.max(5.5, R * 0.085), p.hourHand);
                drawHand(ctx, cx, cy, hrAngle, R * 0.42, -R * 0.08, Math.max(2, R * 0.028), p.face);

                drawHand(ctx, cx, cy, minAngle, R * 0.72, R * 0.12, Math.max(4, R * 0.06), p.minuteHand);
                drawHand(ctx, cx, cy, minAngle, R * 0.64, -R * 0.1, Math.max(1.5, R * 0.02), p.face);

                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.78, R * 0.2, Math.max(1.4, R * 0.015), p.secondHand);
                }
                drawCenterCap(ctx, cx, cy, Math.max(5, R * 0.068), Math.max(2, R * 0.028),
                    root.showSeconds ? p.secondHand : p.accent, p.panel);

            } else if (style === 4) {
                // === ARC (Modern radial progress gauges) ===
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();

                var start = -Math.PI / 2;
                var secR = R * 0.9;
                var minR = R * 0.75;
                var hrR = R * 0.6;
                var arcW = Math.max(5, R * 0.085);

                // Background tracks
                ctx.lineCap = "round";
                ctx.lineWidth = arcW;

                if (root.showSeconds) {
                    ctx.beginPath();
                    ctx.arc(cx, cy, secR, 0, Math.PI * 2);
                    ctx.strokeStyle = alpha(p.secondHand, 0.16);
                    ctx.stroke();

                    ctx.beginPath();
                    ctx.arc(cx, cy, secR, start, start + secAngle, false);
                    ctx.strokeStyle = p.secondHand;
                    ctx.stroke();
                }

                ctx.beginPath();
                ctx.arc(cx, cy, minR, 0, Math.PI * 2);
                ctx.strokeStyle = alpha(p.minuteHand, 0.18);
                ctx.stroke();

                ctx.beginPath();
                ctx.arc(cx, cy, minR, start, start + minAngle, false);
                ctx.strokeStyle = p.minuteHand;
                ctx.stroke();

                ctx.beginPath();
                ctx.arc(cx, cy, hrR, 0, Math.PI * 2);
                ctx.strokeStyle = alpha(p.hourHand, 0.18);
                ctx.stroke();

                ctx.beginPath();
                ctx.arc(cx, cy, hrR, start, start + hrAngle, false);
                ctx.strokeStyle = p.hourHand;
                ctx.stroke();

                // Delicate center dial & hands so it reads analog at a glance
                for (var ai = 0; ai < 12; ai++) {
                    var aa = (ai / 12) * Math.PI * 2 - Math.PI / 2;
                    ctx.beginPath();
                    ctx.arc(cx + Math.cos(aa) * R * 0.45, cy + Math.sin(aa) * R * 0.45,
                        (ai % 3 === 0) ? Math.max(2, R * 0.024) : Math.max(1.2, R * 0.013), 0, Math.PI * 2);
                    ctx.fillStyle = (ai % 3 === 0) ? p.markStrong : alpha(p.mark, 0.6);
                    ctx.fill();
                }

                drawHand(ctx, cx, cy, hrAngle, R * 0.34, 0, Math.max(3.5, R * 0.048), p.hourHand);
                drawHand(ctx, cx, cy, minAngle, R * 0.46, 0, Math.max(2.5, R * 0.032), p.minuteHand);
                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.5, R * 0.08, Math.max(1.3, R * 0.014), p.secondHand);
                }
                drawCenterCap(ctx, cx, cy, Math.max(4, R * 0.05), Math.max(1.8, R * 0.02), p.accent, p.face);

            } else if (style === 5) {
                // === RETRO (Mid-century squircle + crosshair + lollipop second) ===
                drawSquircle(ctx, cx, cy, R, R * 0.46);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = Math.max(2.5, R * 0.035);
                ctx.strokeStyle = p.faceBorder;
                ctx.stroke();

                drawSquircle(ctx, cx, cy, R * 0.91, R * 0.4);
                ctx.lineWidth = 1;
                ctx.strokeStyle = alpha(p.border, 0.7);
                ctx.stroke();

                // Subtle crosshair reticle
                ctx.beginPath();
                ctx.moveTo(cx - R * 0.65, cy);
                ctx.lineTo(cx + R * 0.65, cy);
                ctx.moveTo(cx, cy - R * 0.65);
                ctx.lineTo(cx, cy + R * 0.65);
                ctx.strokeStyle = alpha(p.border, 0.55);
                ctx.lineWidth = 1;
                ctx.stroke();

                // 60 dotted outer markers + bold hour pips
                for (var ri = 0; ri < 60; ri++) {
                    var ria = (ri / 60) * Math.PI * 2 - Math.PI / 2;
                    var isHr = (ri % 5 === 0);
                    var isCard = (ri % 15 === 0);
                    var dotR = R * 0.78;
                    ctx.beginPath();
                    ctx.arc(
                        cx + Math.cos(ria) * dotR,
                        cy + Math.sin(ria) * dotR,
                        isCard ? Math.max(3.8, R * 0.048) : (isHr ? Math.max(2.4, R * 0.03) : Math.max(1, R * 0.011)),
                        0, Math.PI * 2
                    );
                    ctx.fillStyle = isCard ? p.accent : (isHr ? p.markStrong : alpha(p.mark, 0.5));
                    ctx.fill();
                }

                // Chunky mid-century hands
                drawHand(ctx, cx, cy, hrAngle, R * 0.45, R * 0.1, Math.max(6, R * 0.09), p.hourHand);
                drawHand(ctx, cx, cy, minAngle, R * 0.68, R * 0.12, Math.max(4.5, R * 0.065), p.minuteHand);

                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.72, R * 0.2, Math.max(1.5, R * 0.016), p.secondHand);
                    // Lollipop tip
                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(secAngle);
                    ctx.beginPath();
                    ctx.arc(0, -R * 0.56, Math.max(3.8, R * 0.052), 0, Math.PI * 2);
                    ctx.fillStyle = p.secondHand;
                    ctx.fill();
                    ctx.beginPath();
                    ctx.arc(0, -R * 0.56, Math.max(1.6, R * 0.022), 0, Math.PI * 2);
                    ctx.fillStyle = p.todayFg;
                    ctx.fill();
                    ctx.restore();
                }
                drawCenterCap(ctx, cx, cy, Math.max(5.5, R * 0.072), Math.max(2.2, R * 0.028), p.accent, p.panel);

            } else if (style === 6) {
                // === DIVER (Professional dive bezel + chunky lume indices + date window) ===
                // Outer rotating bezel ring
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.panel;
                ctx.fill();
                ctx.lineWidth = Math.max(2, R * 0.025);
                ctx.strokeStyle = p.faceBorder;
                ctx.stroke();

                // Bezel scallops/minute notches + 12 o'clock triangle pip
                for (var db = 0; db < 60; db++) {
                    var dba = (db / 60) * Math.PI * 2 - Math.PI / 2;
                    if (db === 0) {
                        continue;
                    }
                    var dMajor = (db % 5 === 0);
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(dba) * R * (dMajor ? 0.85 : 0.88), cy + Math.sin(dba) * R * (dMajor ? 0.85 : 0.88));
                    ctx.lineTo(cx + Math.cos(dba) * R * 0.96, cy + Math.sin(dba) * R * 0.96);
                    ctx.strokeStyle = (db <= 15) ? p.secondHand : (dMajor ? p.markStrong : alpha(p.mark, 0.55));
                    ctx.lineWidth = dMajor ? Math.max(2.2, R * 0.028) : 1;
                    ctx.stroke();
                }

                // 12 o'clock luminous bezel triangle
                ctx.beginPath();
                ctx.moveTo(cx, cy - R * 0.84);
                ctx.lineTo(cx - R * 0.065, cy - R * 0.955);
                ctx.lineTo(cx + R * 0.065, cy - R * 0.955);
                ctx.closePath();
                ctx.fillStyle = p.accent;
                ctx.fill();

                // Inner deep dial
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.81, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = 1.5;
                ctx.strokeStyle = p.border;
                ctx.stroke();

                // Chunky diver indices (triangle at 12, bars at 6/9, dots elsewhere, date at 3)
                for (var di = 0; di < 12; di++) {
                    if (di === 3) {
                        continue; // reserved for date window
                    }
                    var dia = (di / 12) * Math.PI * 2 - Math.PI / 2;
                    if (di === 0) {
                        ctx.beginPath();
                        ctx.moveTo(cx, cy - R * 0.56);
                        ctx.lineTo(cx - R * 0.08, cy - R * 0.75);
                        ctx.lineTo(cx + R * 0.08, cy - R * 0.75);
                        ctx.closePath();
                        ctx.fillStyle = p.markStrong;
                        ctx.fill();
                    } else if (di === 6 || di === 9) {
                        ctx.save();
                        ctx.translate(cx + Math.cos(dia) * R * 0.66, cy + Math.sin(dia) * R * 0.66);
                        ctx.rotate(dia + Math.PI / 2);
                        ctx.fillStyle = p.markStrong;
                        ctx.fillRect(-R * 0.045, -R * 0.095, R * 0.09, R * 0.19);
                        ctx.restore();
                    } else {
                        ctx.beginPath();
                        ctx.arc(cx + Math.cos(dia) * R * 0.67, cy + Math.sin(dia) * R * 0.67,
                            Math.max(3, R * 0.055), 0, Math.PI * 2);
                        ctx.fillStyle = p.markStrong;
                        ctx.fill();
                        ctx.lineWidth = 1.2;
                        ctx.strokeStyle = p.accent;
                        ctx.stroke();
                    }
                }

                // Date window at 3 o'clock
                var ddw = R * 0.22;
                var ddh = R * 0.16;
                var ddx = cx + R * 0.61 - ddw / 2;
                var ddy = cy - ddh / 2;
                ctx.fillStyle = p.todayFg;
                ctx.fillRect(ddx, ddy, ddw, ddh);
                ctx.strokeStyle = p.accent;
                ctx.lineWidth = 1.2;
                ctx.strokeRect(ddx, ddy, ddw, ddh);
                ctx.fillStyle = p.bg;
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.max(8, Math.round(R * 0.105)) + "px Consolas, monospace";
                ctx.fillText(root.day < 10 ? "0" + root.day : "" + root.day, ddx + ddw / 2, ddy + ddh / 2 + 0.5);

                // Bold diver hands + luminous paddle second hand
                drawTaperedHand(ctx, cx, cy, hrAngle, R * 0.42, R * 0.08, Math.max(6.5, R * 0.1), Math.max(3, R * 0.05), p.hourHand);
                drawTaperedHand(ctx, cx, cy, minAngle, R * 0.64, R * 0.1, Math.max(5, R * 0.075), Math.max(2.2, R * 0.032), p.minuteHand);

                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.72, R * 0.18, Math.max(1.6, R * 0.018), p.secondHand);
                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(secAngle);
                    ctx.beginPath();
                    ctx.arc(0, -R * 0.5, Math.max(4, R * 0.052), 0, Math.PI * 2);
                    ctx.fillStyle = p.secondHand;
                    ctx.fill();
                    ctx.beginPath();
                    ctx.arc(0, -R * 0.5, Math.max(2, R * 0.025), 0, Math.PI * 2);
                    ctx.fillStyle = p.todayFg;
                    ctx.fill();
                    ctx.restore();
                }
                drawCenterCap(ctx, cx, cy, Math.max(5.5, R * 0.072), Math.max(2.2, R * 0.028), p.markStrong, p.bg);

            } else if (style === 7) {
                // === SKELETON (Open-heart animated mechanical gears) ===
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = Math.max(2.5, R * 0.035);
                ctx.strokeStyle = p.faceBorder;
                ctx.stroke();

                // Exposed interlocking gears rotating with time
                drawGear(ctx, cx - R * 0.3, cy - R * 0.24, R * 0.29, R * 0.24, 14, hrAngle * 2,
                    alpha(p.accent, 0.55), alpha(p.panel, 0.85));
                drawGear(ctx, cx + R * 0.28, cy - R * 0.18, R * 0.24, R * 0.19, 12, -minAngle * 1.5,
                    alpha(p.markStrong, 0.45), alpha(p.calendarCell, 0.9));
                drawGear(ctx, cx + R * 0.06, cy + R * 0.3, R * 0.31, R * 0.26, 16, secAngle * 1.2,
                    alpha(p.secondHand, 0.55), alpha(p.panel, 0.82));
                drawGear(ctx, cx, cy, R * 0.2, R * 0.15, 10, -secAngle * 2,
                    alpha(p.accent, 0.7), alpha(p.face, 0.9));

                // Open-heart bridge struts
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.86, 0, Math.PI * 2);
                ctx.lineWidth = 1.5;
                ctx.strokeStyle = alpha(p.markStrong, 0.55);
                ctx.stroke();

                for (var sg = 0; sg < 12; sg++) {
                    var sga = (sg / 12) * Math.PI * 2 - Math.PI / 2;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(sga) * R * 0.76, cy + Math.sin(sga) * R * 0.76);
                    ctx.lineTo(cx + Math.cos(sga) * R * 0.86, cy + Math.sin(sga) * R * 0.86);
                    ctx.strokeStyle = (sg % 3 === 0) ? p.accent : p.markStrong;
                    ctx.lineWidth = (sg % 3 === 0) ? Math.max(2.6, R * 0.032) : Math.max(1.5, R * 0.018);
                    ctx.stroke();
                }

                // Open-framed skeleton hands
                drawSkeletonHand(ctx, cx, cy, hrAngle, R * 0.48, R * 0.1, Math.max(7, R * 0.1), p.hourHand);
                drawSkeletonHand(ctx, cx, cy, minAngle, R * 0.72, R * 0.12, Math.max(5.5, R * 0.075), p.minuteHand);
                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.8, R * 0.22, Math.max(1.2, R * 0.014), p.secondHand);
                }
                drawCenterCap(ctx, cx, cy, Math.max(5, R * 0.065), Math.max(2.2, R * 0.028), p.secondHand, p.face);

            } else if (style === 8) {
                // === NEON (Cyberpunk multi-pass glow) ===
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();

                // Soft glow outer ring passes
                var glows = [
                    { w: R * 0.09, a: 0.12, c: p.accent },
                    { w: R * 0.048, a: 0.28, c: p.accent },
                    { w: Math.max(1.8, R * 0.022), a: 1.0, c: p.accent }
                ];
                for (var g = 0; g < glows.length; g++) {
                    ctx.beginPath();
                    ctx.arc(cx, cy, R * 0.93, 0, Math.PI * 2);
                    ctx.lineWidth = glows[g].w;
                    ctx.strokeStyle = alpha(glows[g].c, glows[g].a);
                    ctx.stroke();
                }

                // Subtle inner glow halo
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.56, 0, Math.PI * 2);
                ctx.lineWidth = Math.max(1.2, R * 0.016);
                ctx.strokeStyle = alpha(p.minuteHand, 0.35);
                ctx.stroke();

                // Neon ticks
                for (var ni = 0; ni < 12; ni++) {
                    var nia = (ni / 12) * Math.PI * 2 - Math.PI / 2;
                    var nCard = (ni % 3 === 0);
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(nia) * R * (nCard ? 0.68 : 0.76), cy + Math.sin(nia) * R * (nCard ? 0.68 : 0.76));
                    ctx.lineTo(cx + Math.cos(nia) * R * 0.86, cy + Math.sin(nia) * R * 0.86);
                    ctx.lineCap = "round";
                    ctx.lineWidth = nCard ? Math.max(5, R * 0.07) : Math.max(3, R * 0.04);
                    ctx.strokeStyle = alpha(nCard ? p.accent : p.minuteHand, 0.28);
                    ctx.stroke();

                    ctx.lineWidth = nCard ? Math.max(2.2, R * 0.028) : Math.max(1.5, R * 0.018);
                    ctx.strokeStyle = nCard ? p.todayFg : p.accent;
                    ctx.stroke();
                }

                // Glowing hour hand (halo + bright core)
                drawHand(ctx, cx, cy, hrAngle, R * 0.48, R * 0.08, Math.max(9, R * 0.12), alpha(p.hourHand, 0.22));
                drawHand(ctx, cx, cy, hrAngle, R * 0.48, R * 0.08, Math.max(4, R * 0.055), p.hourHand);
                drawHand(ctx, cx, cy, hrAngle, R * 0.46, R * 0.06, Math.max(1.6, R * 0.022), p.todayFg);

                // Glowing minute hand
                drawHand(ctx, cx, cy, minAngle, R * 0.72, R * 0.1, Math.max(7, R * 0.095), alpha(p.minuteHand, 0.28));
                drawHand(ctx, cx, cy, minAngle, R * 0.72, R * 0.1, Math.max(3, R * 0.04), p.minuteHand);
                drawHand(ctx, cx, cy, minAngle, R * 0.7, R * 0.08, Math.max(1.2, R * 0.016), p.todayFg);

                // Glowing second needle
                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.8, R * 0.2, Math.max(5, R * 0.065), alpha(p.secondHand, 0.3));
                    drawHand(ctx, cx, cy, secAngle, R * 0.8, R * 0.2, Math.max(1.6, R * 0.018), p.secondHand);
                }
                drawCenterCap(ctx, cx, cy, Math.max(7, R * 0.085), 0, alpha(p.accent, 0.28), p.face);
                drawCenterCap(ctx, cx, cy, Math.max(3.5, R * 0.046), Math.max(1.5, R * 0.018), p.todayFg, p.accent);

            } else if (style === 9) {
                // === SUNBURST (Luxury guilloche sunrays + dauphine faceted hands) ===
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();

                // 24 alternating sunray wedge facets
                var rays = 24;
                var rayStep = (Math.PI * 2) / rays;
                for (var ry = 0; ry < rays; ry++) {
                    var rya = ry * rayStep - Math.PI / 2;
                    ctx.beginPath();
                    ctx.moveTo(cx, cy);
                    ctx.arc(cx, cy, R * 0.96, rya, rya + rayStep, false);
                    ctx.closePath();
                    ctx.fillStyle = (ry % 2 === 0) ? alpha(p.accent, 0.08) : alpha(p.panel, 0.35);
                    ctx.fill();
                }

                // Polished outer ring
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.lineWidth = Math.max(2.5, R * 0.03);
                ctx.strokeStyle = p.accent;
                ctx.stroke();

                // Inner minute bead track
                for (var mb = 0; mb < 60; mb++) {
                    if (mb % 5 === 0) {
                        continue;
                    }
                    var mba = (mb / 60) * Math.PI * 2 - Math.PI / 2;
                    ctx.beginPath();
                    ctx.arc(cx + Math.cos(mba) * R * 0.87, cy + Math.sin(mba) * R * 0.87,
                        Math.max(1, R * 0.012), 0, Math.PI * 2);
                    ctx.fillStyle = alpha(p.markStrong, 0.55);
                    ctx.fill();
                }

                // Applied wedge hour markers
                for (var wm = 0; wm < 12; wm++) {
                    var wma = (wm / 12) * Math.PI * 2;
                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(wma);
                    var wh = (wm % 3 === 0) ? R * 0.17 : R * 0.12;
                    var ww = (wm % 3 === 0) ? R * 0.048 : R * 0.032;
                    ctx.beginPath();
                    ctx.moveTo(-ww * 0.5, -R * 0.9);
                    ctx.lineTo(ww * 0.5, -R * 0.9);
                    ctx.lineTo(0, -R * 0.9 + wh);
                    ctx.closePath();
                    ctx.fillStyle = (wm % 3 === 0) ? p.accent : p.markStrong;
                    ctx.fill();
                    ctx.restore();
                }

                // Two-tone dauphine hands
                drawDauphineHand(ctx, cx, cy, hrAngle, R * 0.5, R * 0.11, Math.max(4.5, R * 0.068), p.hourHand, p.muted);
                drawDauphineHand(ctx, cx, cy, minAngle, R * 0.76, R * 0.13, Math.max(3.5, R * 0.05), p.todayFg, p.accent);
                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.83, R * 0.18, Math.max(1.1, R * 0.012), p.secondHand);
                }
                drawCenterCap(ctx, cx, cy, Math.max(4, R * 0.055), Math.max(1.8, R * 0.022), p.accent, p.face);

            } else if (style === 10) {
                // === ORBIT (Space-age planetary orbital rings) ===
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = 1.5;
                ctx.strokeStyle = alpha(p.border, 0.9);
                ctx.stroke();

                // Subtle deterministic starfield
                for (var st = 0; st < 28; st++) {
                    var sta = (st * 2.39996) % (Math.PI * 2); // golden angle
                    var str = R * (0.28 + ((st * 37) % 68) / 100);
                    ctx.beginPath();
                    ctx.arc(cx + Math.cos(sta) * str, cy + Math.sin(sta) * str,
                        (st % 5 === 0) ? Math.max(1.5, R * 0.016) : Math.max(0.9, R * 0.009),
                        0, Math.PI * 2);
                    ctx.fillStyle = alpha(p.text, (st % 4 === 0) ? 0.45 : 0.2);
                    ctx.fill();
                }

                // 3 orbital rings: hour (inner), minute (middle), second (outer)
                var hrOrbit = R * 0.42;
                var minOrbit = R * 0.65;
                var secOrbit = R * 0.86;

                ctx.setLineDash([3, 4]);
                ctx.lineWidth = 1.2;
                ctx.strokeStyle = alpha(p.hourHand, 0.35);
                ctx.beginPath();
                ctx.arc(cx, cy, hrOrbit, 0, Math.PI * 2);
                ctx.stroke();

                ctx.strokeStyle = alpha(p.minuteHand, 0.4);
                ctx.beginPath();
                ctx.arc(cx, cy, minOrbit, 0, Math.PI * 2);
                ctx.stroke();

                if (root.showSeconds) {
                    ctx.strokeStyle = alpha(p.secondHand, 0.4);
                    ctx.beginPath();
                    ctx.arc(cx, cy, secOrbit, 0, Math.PI * 2);
                    ctx.stroke();
                }
                ctx.setLineDash([]);

                // Glowing central star/sun
                drawCenterCap(ctx, cx, cy, Math.max(11, R * 0.16), 0, alpha(p.accent, 0.16), p.face);
                drawCenterCap(ctx, cx, cy, Math.max(7, R * 0.1), Math.max(3, R * 0.045), p.accent, p.todayFg);

                // Orbit tether lines + planets
                var ha = hrAngle - Math.PI / 2;
                var ma2 = minAngle - Math.PI / 2;
                var sa2 = secAngle - Math.PI / 2;

                ctx.beginPath();
                ctx.moveTo(cx, cy);
                ctx.lineTo(cx + Math.cos(ha) * hrOrbit, cy + Math.sin(ha) * hrOrbit);
                ctx.strokeStyle = alpha(p.hourHand, 0.35);
                ctx.lineWidth = 1.5;
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(cx, cy);
                ctx.lineTo(cx + Math.cos(ma2) * minOrbit, cy + Math.sin(ma2) * minOrbit);
                ctx.strokeStyle = alpha(p.minuteHand, 0.35);
                ctx.stroke();

                // Hour planet (large)
                var hx = cx + Math.cos(ha) * hrOrbit;
                var hy = cy + Math.sin(ha) * hrOrbit;
                drawCenterCap(ctx, hx, hy, Math.max(10, R * 0.12), 0, alpha(p.hourHand, 0.2), p.face);
                drawCenterCap(ctx, hx, hy, Math.max(6.5, R * 0.08), Math.max(2.2, R * 0.028), p.hourHand, p.accent);

                // Minute planet (medium)
                var mx = cx + Math.cos(ma2) * minOrbit;
                var my = cy + Math.sin(ma2) * minOrbit;
                drawCenterCap(ctx, mx, my, Math.max(8, R * 0.095), 0, alpha(p.minuteHand, 0.25), p.face);
                drawCenterCap(ctx, mx, my, Math.max(5, R * 0.062), 0, p.minuteHand, p.face);

                // Second moon (small)
                if (root.showSeconds) {
                    var sx = cx + Math.cos(sa2) * secOrbit;
                    var sy = cy + Math.sin(sa2) * secOrbit;
                    drawCenterCap(ctx, sx, sy, Math.max(6, R * 0.072), 0, alpha(p.secondHand, 0.28), p.face);
                    drawCenterCap(ctx, sx, sy, Math.max(3.6, R * 0.042), 0, p.secondHand, p.face);
                }

            } else if (style === 11) {
                // === BINARY (Segmented LED radial dot clock) ===
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = 1.5;
                ctx.strokeStyle = p.border;
                ctx.stroke();

                // Outer 60-segment LED ring (lit up to current second / minute)
                for (var bs = 0; bs < 60; bs++) {
                    var bsa = (bs / 60) * Math.PI * 2 - Math.PI / 2;
                    var lit = root.showSeconds ? (bs <= root.second) : (bs <= root.minute);
                    var bColor = root.showSeconds ? p.secondHand : p.minuteHand;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(bsa) * R * 0.84, cy + Math.sin(bsa) * R * 0.84);
                    ctx.lineTo(cx + Math.cos(bsa) * R * 0.93, cy + Math.sin(bsa) * R * 0.93);
                    ctx.lineWidth = Math.max(2, R * 0.032);
                    ctx.lineCap = "butt";
                    ctx.strokeStyle = lit ? bColor : alpha(p.border, 0.55);
                    ctx.stroke();
                }

                // Middle 12-segment hour LED blocks (lit up to current 12h hour)
                var hr12 = root.hour % 12;
                for (var bh = 0; bh < 12; bh++) {
                    var bha0 = (bh / 12) * Math.PI * 2 - Math.PI / 2 + 0.06;
                    var bha1 = ((bh + 1) / 12) * Math.PI * 2 - Math.PI / 2 - 0.06;
                    var hrLit = (bh <= hr12);
                    ctx.beginPath();
                    ctx.arc(cx, cy, R * 0.68, bha0, bha1, false);
                    ctx.lineWidth = Math.max(5, R * 0.085);
                    ctx.lineCap = "butt";
                    ctx.strokeStyle = (bh === hr12) ? p.accent : (hrLit ? alpha(p.minuteHand, 0.65) : alpha(p.panel, 0.95));
                    ctx.stroke();
                }

                // Inner crisp crosshair + minimalist digital-age hands
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.53, 0, Math.PI * 2);
                ctx.lineWidth = 1;
                ctx.strokeStyle = alpha(p.border, 0.8);
                ctx.stroke();

                drawHand(ctx, cx, cy, hrAngle, R * 0.34, 0, Math.max(4, R * 0.056), p.hourHand);
                drawHand(ctx, cx, cy, minAngle, R * 0.49, 0, Math.max(2.6, R * 0.036), p.minuteHand);
                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.52, R * 0.1, Math.max(1.3, R * 0.015), p.secondHand);
                }
                drawCenterCap(ctx, cx, cy, Math.max(4.5, R * 0.058), Math.max(2, R * 0.025), p.accent, p.face);

            } else {
                // === CLASSIC (Dress watch: Arabic 1–12, chapter ring, tapered hands) ===
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fillStyle = p.face;
                ctx.fill();
                ctx.lineWidth = Math.max(2.5, R * 0.032);
                ctx.strokeStyle = p.faceBorder;
                ctx.stroke();

                // Subtle inner chapter ring
                ctx.beginPath();
                ctx.arc(cx, cy, R * 0.89, 0, Math.PI * 2);
                ctx.lineWidth = 1;
                ctx.strokeStyle = alpha(p.border, 0.8);
                ctx.stroke();

                // 60 minute ticks + 12 hour marks
                for (var k = 0; k < 60; k++) {
                    var ka = (k / 60) * Math.PI * 2 - Math.PI / 2;
                    var isHour = (k % 5 === 0);
                    var isCardinal = (k % 15 === 0);
                    var outer = R * 0.89;
                    var inner = isCardinal ? R * 0.77 : (isHour ? R * 0.8 : R * 0.84);
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(ka) * inner, cy + Math.sin(ka) * inner);
                    ctx.lineTo(cx + Math.cos(ka) * outer, cy + Math.sin(ka) * outer);
                    ctx.strokeStyle = isCardinal ? p.markStrong : (isHour ? p.text : alpha(p.mark, 0.55));
                    ctx.lineWidth = isCardinal ? Math.max(2.6, R * 0.032) : (isHour ? Math.max(1.8, R * 0.022) : 1);
                    ctx.lineCap = "round";
                    ctx.stroke();
                }

                // Arabic numerals 1..12
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                var numFont = Math.max(9, Math.round(R * 0.145));
                ctx.font = "bold " + numFont + "px Consolas, monospace";
                for (var n = 1; n <= 12; n++) {
                    var na = (n / 12) * Math.PI * 2 - Math.PI / 2;
                    var nr = R * 0.65;
                    ctx.fillStyle = (n % 3 === 0) ? p.markStrong : p.text;
                    ctx.fillText("" + n, cx + Math.cos(na) * nr, cy + Math.sin(na) * nr);
                }

                // Tapered dress-watch hands
                drawTaperedHand(ctx, cx, cy, hrAngle, R * 0.46, R * 0.1, Math.max(5.5, R * 0.085), Math.max(2.5, R * 0.035), p.hourHand);
                drawTaperedHand(ctx, cx, cy, minAngle, R * 0.68, R * 0.12, Math.max(4, R * 0.058), Math.max(1.8, R * 0.024), p.minuteHand);

                if (root.showSeconds) {
                    drawHand(ctx, cx, cy, secAngle, R * 0.78, R * 0.2, Math.max(1.3, R * 0.015), p.secondHand);
                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(secAngle);
                    ctx.beginPath();
                    ctx.arc(0, R * 0.13, Math.max(2.4, R * 0.03), 0, Math.PI * 2);
                    ctx.fillStyle = p.secondHand;
                    ctx.fill();
                    ctx.restore();
                }
                drawCenterCap(ctx, cx, cy, Math.max(4.5, R * 0.06), Math.max(2, R * 0.024),
                    root.showSeconds ? p.secondHand : p.minuteHand, p.panel);
            }
        }
    }
}
