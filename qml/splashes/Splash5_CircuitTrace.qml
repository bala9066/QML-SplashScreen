import QtQuick 2.14

SplashBase {
    id: splash

    // PCB Circuit Board with animated signal traces
    Canvas {
        id: circuitCanvas
        anchors.fill: parent
        z: 10

        property real t: 0
        property var traces: []
        property var components: []

        Component.onCompleted: {
            var w = width, h = height;
            // Create circuit traces (paths of connected points)
            traces = [
                { points: [{x:80,y:80},{x:200,y:80},{x:200,y:150},{x:350,y:150},{x:350,y:80},{x:500,y:80}], progress: 0, color: "#7ee787", speed: 0.008 },
                { points: [{x:80,y:200},{x:150,y:200},{x:150,y:280},{x:300,y:280},{x:300,y:200},{x:450,y:200},{x:450,y:300},{x:600,y:300}], progress: 0, color: "#58a6ff", speed: 0.006 },
                { points: [{x:120,y:350},{x:250,y:350},{x:250,y:250},{x:400,y:250},{x:400,y:350},{x:550,y:350}], progress: 0, color: "#f78166", speed: 0.007 },
                { points: [{x:500,y:80},{x:500,y:200},{x:600,y:200},{x:600,y:100},{x:750,y:100}], progress: 0, color: "#d2a8ff", speed: 0.009 },
                { points: [{x:550,y:350},{x:700,y:350},{x:700,y:250},{x:800,y:250}], progress: 0, color: "#f0883e", speed: 0.01 },
            ];
            // IC chips and components
            components = [
                { x: 170, y: 120, w: 60, h: 60, label: "CPU", lit: false },
                { x: 310, y: 120, w: 70, h: 40, label: "FPGA", lit: false },
                { x: 260, y: 240, w: 80, h: 40, label: "RF IC", lit: false },
                { x: 440, y: 170, w: 40, h: 60, label: "ADC", lit: false },
                { x: 660, y: 220, w: 60, h: 50, label: "DAC", lit: false },
            ];
        }

        Timer {
            interval: 30; running: true; repeat: true
            onTriggered: {
                circuitCanvas.t += 0.03;
                for (var i = 0; i < circuitCanvas.traces.length; i++) {
                    circuitCanvas.traces[i].progress = Math.min(1, circuitCanvas.traces[i].progress + circuitCanvas.traces[i].speed);
                }
                // Light up components when the nearest trace reaches them
                for (var c = 0; c < circuitCanvas.components.length; c++) {
                    circuitCanvas.components[c].lit = circuitCanvas.t > 1.5 + c * 0.5;
                }
                circuitCanvas.requestPaint();
            }
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            // PCB background with subtle pattern
            ctx.fillStyle = "#0a1a0a";
            ctx.fillRect(0, 0, width, height);

            // Draw via holes / pads
            ctx.fillStyle = "#1a2a1a";
            for (var vx = 20; vx < width; vx += 40) {
                for (var vy = 20; vy < height - 80; vy += 40) {
                    ctx.beginPath(); ctx.arc(vx, vy, 2, 0, Math.PI * 2); ctx.fill();
                }
            }

            // Draw traces
            for (var i = 0; i < traces.length; i++) {
                var tr = traces[i];
                var pts = tr.points;

                // Background trace (dim)
                ctx.strokeStyle = "rgba(48, 54, 61, 0.4)";
                ctx.lineWidth = 3;
                ctx.beginPath();
                ctx.moveTo(pts[0].x, pts[0].y);
                for (var j = 1; j < pts.length; j++) ctx.lineTo(pts[j].x, pts[j].y);
                ctx.stroke();

                // Lit trace (up to progress)
                if (tr.progress > 0) {
                    // Calculate total length
                    var totalLen = 0;
                    for (var j = 1; j < pts.length; j++) {
                        totalLen += Math.sqrt(Math.pow(pts[j].x - pts[j-1].x, 2) + Math.pow(pts[j].y - pts[j-1].y, 2));
                    }
                    var drawLen = totalLen * tr.progress;

                    ctx.strokeStyle = tr.color;
                    ctx.lineWidth = 3;
                    ctx.shadowColor = tr.color;
                    ctx.shadowBlur = 8;
                    ctx.beginPath();
                    ctx.moveTo(pts[0].x, pts[0].y);
                    var accLen = 0;
                    for (var j = 1; j < pts.length; j++) {
                        var segLen = Math.sqrt(Math.pow(pts[j].x - pts[j-1].x, 2) + Math.pow(pts[j].y - pts[j-1].y, 2));
                        if (accLen + segLen <= drawLen) {
                            ctx.lineTo(pts[j].x, pts[j].y);
                            accLen += segLen;
                        } else {
                            var ratio = (drawLen - accLen) / segLen;
                            ctx.lineTo(pts[j-1].x + (pts[j].x - pts[j-1].x) * ratio,
                                       pts[j-1].y + (pts[j].y - pts[j-1].y) * ratio);
                            break;
                        }
                    }
                    ctx.stroke();
                    ctx.shadowBlur = 0;

                    // Signal pulse dot at the end of drawn trace
                    var lastSeg = Math.min(drawLen, totalLen);
                    var dotAccLen = 0;
                    for (var j = 1; j < pts.length; j++) {
                        var segLen2 = Math.sqrt(Math.pow(pts[j].x - pts[j-1].x, 2) + Math.pow(pts[j].y - pts[j-1].y, 2));
                        if (dotAccLen + segLen2 >= lastSeg) {
                            var r = (lastSeg - dotAccLen) / segLen2;
                            var dx = pts[j-1].x + (pts[j].x - pts[j-1].x) * r;
                            var dy = pts[j-1].y + (pts[j].y - pts[j-1].y) * r;
                            ctx.fillStyle = "#ffffff";
                            ctx.shadowColor = tr.color; ctx.shadowBlur = 12;
                            ctx.beginPath(); ctx.arc(dx, dy, 4, 0, Math.PI * 2); ctx.fill();
                            ctx.shadowBlur = 0;
                            break;
                        }
                        dotAccLen += segLen2;
                    }
                }
            }

            // Draw components (IC chips)
            for (var c = 0; c < components.length; c++) {
                var comp = components[c];
                ctx.fillStyle = comp.lit ? "#1a2a1a" : "#0f180f";
                ctx.strokeStyle = comp.lit ? "#7ee787" : "#30363d";
                ctx.lineWidth = 1.5;
                if (comp.lit) { ctx.shadowColor = "#7ee787"; ctx.shadowBlur = 6; }
                ctx.fillRect(comp.x, comp.y, comp.w, comp.h);
                ctx.strokeRect(comp.x, comp.y, comp.w, comp.h);
                ctx.shadowBlur = 0;

                // Pin legs
                for (var pin = 0; pin < 4; pin++) {
                    var px = comp.x + comp.w * (pin + 0.5) / 4;
                    ctx.fillStyle = comp.lit ? "#7ee787" : "#30363d";
                    ctx.fillRect(px - 1, comp.y - 5, 2, 5);
                    ctx.fillRect(px - 1, comp.y + comp.h, 2, 5);
                }

                // Label
                ctx.fillStyle = comp.lit ? "#7ee787" : "#484f58";
                ctx.font = "bold 9px Consolas";
                ctx.fillText(comp.label, comp.x + comp.w / 2 - ctx.measureText(comp.label).width / 2, comp.y + comp.h / 2 + 3);
            }
        }
    }
}
