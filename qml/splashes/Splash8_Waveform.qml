import QtQuick 2.14

SplashBase {
    id: splash

    // Waveform Generator — multiple animated waveforms
    Canvas {
        id: wfCanvas
        anchors.fill: parent
        z: 10

        property real t: 0

        Timer {
            interval: 25; running: true; repeat: true
            onTriggered: { wfCanvas.t += 0.08; wfCanvas.requestPaint(); }
        }

        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height;
            ctx.clearRect(0, 0, w, h);

            var ox = 70, pw = w - 130;
            var waveforms = [
                { name: "Sine", color: "#a371f7", yOff: 70, amplitude: 40, func: function(x, t) { return Math.sin(x * 4 + t); } },
                { name: "Square", color: "#58a6ff", yOff: 170, amplitude: 35, func: function(x, t) { return Math.sin(x * 3 + t * 0.8) > 0 ? 1 : -1; } },
                { name: "Triangle", color: "#7ee787", yOff: 270, amplitude: 35, func: function(x, t) { return Math.asin(Math.sin(x * 3.5 + t * 0.9)) / (Math.PI / 2); } },
                { name: "Sawtooth", color: "#f78166", yOff: 370, amplitude: 35, func: function(x, t) { var v = ((x * 2 + t * 0.7) / Math.PI) % 2; return v > 1 ? v - 2 : v; } }
            ];

            for (var wi = 0; wi < waveforms.length; wi++) {
                var wf = waveforms[wi];
                var cy = wf.yOff;
                var ph = 75;

                // Mini grid
                ctx.strokeStyle = "rgba(48, 54, 61, 0.3)"; ctx.lineWidth = 0.5;
                for (var gx = 0; gx <= 8; gx++) {
                    var xx = ox + pw * gx / 8;
                    ctx.beginPath(); ctx.moveTo(xx, cy - ph / 2); ctx.lineTo(xx, cy + ph / 2); ctx.stroke();
                }
                ctx.strokeStyle = "rgba(48, 54, 61, 0.5)";
                ctx.beginPath(); ctx.moveTo(ox, cy); ctx.lineTo(ox + pw, cy); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(ox, cy - ph / 2); ctx.lineTo(ox + pw, cy - ph / 2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(ox, cy + ph / 2); ctx.lineTo(ox + pw, cy + ph / 2); ctx.stroke();

                // Waveform name
                ctx.fillStyle = wf.color; ctx.font = "bold 11px Consolas";
                ctx.fillText(wf.name, 10, cy + 4);

                // Draw waveform
                ctx.strokeStyle = wf.color; ctx.lineWidth = 2;
                ctx.shadowColor = wf.color; ctx.shadowBlur = 4;
                ctx.beginPath();
                for (var x = 0; x <= pw; x++) {
                    var nx = x / pw * Math.PI * 2;
                    var val = wf.func(nx, t);
                    var py = cy - val * wf.amplitude;
                    if (x === 0) ctx.moveTo(ox + x, py);
                    else ctx.lineTo(ox + x, py);
                }
                ctx.stroke();
                ctx.shadowBlur = 0;

                // Frequency and amplitude info
                ctx.fillStyle = "#8b949e"; ctx.font = "10px Consolas";
                var freqVal = [1000, 750, 1250, 500];
                ctx.fillText(freqVal[wi] + " Hz  |  " + (wf.amplitude / 40 * 5).toFixed(1) + " Vpp", ox + pw + 8, cy + 4);
            }

            // Header
            ctx.fillStyle = "#a371f7"; ctx.font = "bold 10px Consolas";
            ctx.fillText("ARBITRARY WAVEFORM GENERATOR  |  Fs: 100 MSPS  |  14-bit DAC  |  50Ω Output", 30, 22);
        }
    }
}
