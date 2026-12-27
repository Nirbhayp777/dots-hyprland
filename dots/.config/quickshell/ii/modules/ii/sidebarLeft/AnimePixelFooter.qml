import QtQuick
import qs.modules.common

Item {
    id: root
    implicitHeight: 92
    clip: true

    property int tick: 0
    property real scrollX: 0
    property int hopFrames: 0
    property int heartTimer: 0
    property int forcedActionTicks: 0
    property real heartX: 0
    property real heartY: 0

    // Action cycle: 0 = walking together, 1 = stop & headpat, 2 = happy bounce walk
    readonly property int currentAction: {
        if (root.forcedActionTicks > 0)
            return 1;
        return Math.floor(root.tick / 20) % 3;
    }

    // Crisp retro pixel-art animation clock (~5.5 FPS), paused when hidden
    Timer {
        id: animTimer
        interval: 185
        repeat: true
        running: root.visible && root.width > 0
        onTriggered: {
            root.tick = (root.tick + 1) % 10000;
            // Side-scroll the platform as they walk; pause during the cozy headpat moment
            if (root.currentAction !== 1)
                root.scrollX = (root.scrollX + 3) % 100000;
            if (root.hopFrames > 0)
                root.hopFrames -= 1;
            if (root.heartTimer > 0)
                root.heartTimer -= 1;
            if (root.forcedActionTicks > 0)
                root.forcedActionTicks -= 1;
            pixelCanvas.requestPaint();
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            root.hopFrames = 5;
            root.heartTimer = 14;
            root.forcedActionTicks = 16;
            root.heartX = mouse.x;
            root.heartY = Math.min(48, Math.max(12, mouse.y));
            pixelCanvas.requestPaint();
        }
    }

    Canvas {
        id: pixelCanvas
        anchors.fill: parent
        antialiasing: false
        smooth: false

        readonly property int px: 2

        function drawSprite(ctx, rows, x, y, palette, flipX, pSize) {
            for (let r = 0; r < rows.length; r++) {
                const line = rows[r];
                const cols = line.length;
                for (let c = 0; c < cols; c++) {
                    const ch = line[c];
                    if (ch === "." || ch === " ")
                        continue;
                    const color = palette[ch];
                    if (!color)
                        continue;
                    const dc = flipX ? (cols - 1 - c) : c;
                    ctx.fillStyle = color;
                    ctx.fillRect(Math.round(x + dc * pSize), Math.round(y + r * pSize), pSize, pSize);
                }
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            const w = width;
            const h = height;
            ctx.clearRect(0, 0, w, h);

            const p = pixelCanvas.px;
            const t = root.tick;
            const action = root.currentAction;
            const platformH = 5 * p; // 15px elevated mossy stone platform
            const groundY = h - platformH;

            // ── 1. Demon Slayer Moonlit Night Sky (Mt. Fujikasane Parallax) ──
            const platX = 8;
            const platW = w - 16;
            const wrap = (val, span) => ((val % span) + span) % span;
            const sc = Math.round(root.scrollX);

            // Clipped to platform width so scrolling layers wrap cleanly
            ctx.save();
            ctx.beginPath();
            ctx.rect(platX, 0, platW, h);
            ctx.clip();

            // Luminous circular pixel full moon with layered glow (upper-right sky)
            const moonX = platX + Math.round(platW * 0.80);
            const moonY = 20;
            const drawCircle = (cx, cy, r, fill) => {
                ctx.fillStyle = fill;
                for (let dy = -r; dy <= r; dy += 2) {
                    const halfW = Math.floor(Math.sqrt(r * r - dy * dy) / 2) * 2;
                    if (halfW > 0)
                        ctx.fillRect(cx - halfW, cy + dy, halfW * 2, 2);
                }
            };
            drawCircle(moonX, moonY, 24, "rgba(180, 168, 255, 0.06)");
            drawCircle(moonX, moonY, 18, "rgba(210, 200, 255, 0.12)");
            drawCircle(moonX, moonY, 14, "rgba(232, 226, 255, 0.22)");
            drawCircle(moonX, moonY, 10, "rgba(248, 246, 255, 0.96)");
            // Bright core highlight & subtle crater shading
            ctx.fillStyle = "#ffffff";
            ctx.fillRect(moonX - 6, moonY - 6, 8, 6);
            ctx.fillStyle = "rgba(196, 186, 232, 0.55)";
            ctx.fillRect(moonX + 2, moonY - 2, 4, 4);
            ctx.fillRect(moonX - 4, moonY + 2, 4, 2);
            ctx.fillRect(moonX + 4, moonY + 2, 2, 2);

            // Twinkling stars
            const stars = [
                { x: platX + platW * 0.10, y: 12, col: "#f5e9ff" },
                { x: platX + platW * 0.26, y: 18, col: "#ffd97d" },
                { x: platX + platW * 0.42, y: 9,  col: "#c49bff" },
                { x: platX + platW * 0.58, y: 15, col: "#99e2b4" },
                { x: platX + platW * 0.67, y: 8,  col: "#f5e9ff" }
            ];
            for (let i = 0; i < stars.length; i++) {
                const s = stars[i];
                const on = (t + i * 3) % 8 < 4;
                ctx.fillStyle = s.col;
                ctx.globalAlpha = on ? 0.85 : 0.28;
                ctx.fillRect(Math.round(s.x), Math.round(s.y), 2, 2);
                if (on) {
                    ctx.fillRect(Math.round(s.x - 2), Math.round(s.y), 2, 2);
                    ctx.fillRect(Math.round(s.x + 2), Math.round(s.y), 2, 2);
                }
            }
            ctx.globalAlpha = 1.0;

            // 3 Big Crisp Pixel-Art Mountain Ranges (solid fills, zero vertical banding)
            const drawRidge = (period, speed, baseColor, rimColor, rimRightColor, peakFn) => {
                const off = wrap(Math.round(sc * speed), period);
                const step = p * 4; // 8px chunky retro pixel steps
                let prevH = -1;
                for (let x = platX; x < platX + platW; x += step) {
                    const wx = (x - platX + off) % period;
                    const hgt = Math.max(0, Math.round(peakFn(wx / period) / (p * 2)) * (p * 2));
                    if (hgt <= 0) {
                        prevH = 0;
                        continue;
                    }
                    const topY = groundY - hgt;
                    ctx.fillStyle = baseColor;
                    ctx.fillRect(x, topY, step, hgt);

                    const slopeDownRight = (prevH >= 0 && hgt < prevH);
                    ctx.fillStyle = slopeDownRight ? rimRightColor : rimColor;
                    ctx.fillRect(x, topY, step, p);
                    prevH = hgt;
                }
            };

            // Far grand peaks (2 broad peaks with soft subtle moonlight rim)
            drawRidge(
                Math.max(380, platW), 0.08,
                "#151324", "#2b2847", "#3f3b63",
                (u) => 38 + Math.sin(u * Math.PI * 2) * 18 + Math.cos(u * Math.PI * 4 + 0.6) * 8
            );
            // Mid sweeping range (3 overlapping ridges with muted slate-indigo rim)
            drawRidge(
                Math.max(340, platW), 0.14,
                "#1a182e", "#302f52", "#474670",
                (u) => 28 + Math.sin(u * Math.PI * 2 + 1.8) * 11 + Math.sin(u * Math.PI * 6 + 0.4) * 7
            );
            // Near misty foothill ridge (quiet dark blue-violet rim)
            drawRidge(
                Math.max(280, platW), 0.22,
                "#141624", "#272e45", "#384261",
                (u) => 16 + Math.cos(u * Math.PI * 2 + 0.9) * 5 + Math.sin(u * Math.PI * 4) * 4
            );
            // Soft horizontal mist band hugging the base of the mountains
            ctx.fillStyle = "rgba(180, 178, 224, 0.04)";
            ctx.fillRect(platX, groundY - 14, platW, 8);
            ctx.fillStyle = "rgba(210, 208, 245, 0.03)";
            ctx.fillRect(platX, groundY - 8, platW, 6);

            // 2 dense, unevenly spaced bamboo groves with many varied-height stalks (0.35x parallax)
            const bamSpan = 340;
            const bamOff = wrap(Math.round(sc * 0.35), bamSpan);
            const bamGroups = [
                [
                    { dx: 0,  h: 26, w: 2, back: true },
                    { dx: 3,  h: 48, w: 3, back: true },
                    { dx: 7,  h: 72, w: 3, back: false },
                    { dx: 11, h: 38, w: 2, back: true },
                    { dx: 14, h: 64, w: 3, back: false },
                    { dx: 19, h: 52, w: 2, back: true },
                    { dx: 22, h: 74, w: 3, back: false },
                    { dx: 27, h: 42, w: 3, back: false },
                    { dx: 31, h: 24, w: 2, back: true },
                    { dx: 35, h: 56, w: 2, back: true }
                ],
                [
                    { dx: 218, h: 30, w: 2, back: true },
                    { dx: 221, h: 54, w: 3, back: false },
                    { dx: 226, h: 40, w: 2, back: true },
                    { dx: 229, h: 68, w: 3, back: false },
                    { dx: 234, h: 34, w: 2, back: true },
                    { dx: 237, h: 62, w: 3, back: false },
                    { dx: 242, h: 72, w: 3, back: true },
                    { dx: 246, h: 46, w: 2, back: false },
                    { dx: 250, h: 22, w: 2, back: true }
                ]
            ];
            for (let gx = platX - bamOff; gx < platX + platW + bamSpan; gx += bamSpan) {
                for (let g = 0; g < bamGroups.length; g++) {
                    const group = bamGroups[g];
                    for (let i = 0; i < group.length; i++) {
                        const b = group[i];
                        const bx = gx + b.dx;
                        if (bx + 6 < platX || bx - 6 > platX + platW)
                            continue;
                        const stalkCol = b.back ? "rgba(28, 54, 46, 0.55)" : "rgba(42, 82, 68, 0.68)";
                        const nodeCol = b.back ? "rgba(46, 86, 72, 0.60)" : "rgba(78, 140, 114, 0.72)";
                        ctx.fillStyle = stalkCol;
                        ctx.fillRect(bx, groundY - b.h, b.w, b.h);
                        ctx.fillStyle = nodeCol;
                        for (let ny = groundY - 12; ny > groundY - b.h + 4; ny -= 12) {
                            ctx.fillRect(bx, ny, b.w, 1);
                        }
                        // Subtle leaf tufts near top of foreground stalks
                        if (!b.back) {
                            const leafSway = ((t + g * 3 + i) % 10 < 5) ? 0 : 1;
                            ctx.fillStyle = "rgba(64, 122, 96, 0.58)";
                            ctx.fillRect(bx - 3 + leafSway, groundY - b.h + 6, 3, 2);
                            ctx.fillRect(bx + b.w + leafSway, groundY - b.h + 12, 3, 2);
                        }
                    }
                }
            }

            // Ambient drifting petals & warm golden fireflies
            const petals = [
                { x: (platX + platW * 0.14 + t * 2.0) % platW + platX, y: 20 + Math.sin(t * 0.35) * 5, col: "#c49bff" },
                { x: (platX + platW * 0.42 + t * 1.4) % platW + platX, y: 12 + Math.cos(t * 0.3) * 4,  col: "#f7a8be" },
                { x: (platX + platW * 0.68 + t * 2.1) % platW + platX, y: 24 + Math.sin(t * 0.4 + 1) * 5, col: "#c49bff" },
                { x: (platX + platW * 0.88 + t * 1.6) % platW + platX, y: 18 + Math.cos(t * 0.38 + 2) * 4, col: "#ffd97d" }
            ];
            for (let i = 0; i < petals.length; i++) {
                const pt = petals[i];
                ctx.fillStyle = pt.col;
                ctx.globalAlpha = i === 3 ? (0.45 + 0.4 * Math.abs(Math.sin(t * 0.5))) : 0.55;
                ctx.fillRect(Math.round(pt.x), Math.round(pt.y), 2, 2);
                ctx.fillRect(Math.round(pt.x + 2), Math.round(pt.y + 1), 2, 2);
            }
            ctx.globalAlpha = 1.0;

            // ── 2. Midground Shrine Torii Gate (0.65x parallax) ──
            const toriiSpan = platW + 140;
            const toriiX = platX - 50 + wrap(Math.round(platW * 0.58 - sc * 0.65), toriiSpan);
            const toriiY = groundY - 40;
            ctx.fillStyle = "#5e2228";
            ctx.fillRect(toriiX + 6, toriiY + 8, 4, 32);
            ctx.fillRect(toriiX + 28, toriiY + 8, 4, 32);
            ctx.fillStyle = "#7a2c33";
            ctx.fillRect(toriiX, toriiY + 2, 38, 4);
            ctx.fillRect(toriiX + 4, toriiY + 10, 30, 3);
            ctx.fillStyle = "#1c1821";
            ctx.fillRect(toriiX - 2, toriiY, 42, 3);
            ctx.fillRect(toriiX + 17, toriiY + 6, 4, 4);

            // ── 3. Elevated Scrolling Mossy Stone Platform ──
            ctx.fillStyle = "#565669";
            ctx.fillRect(platX + p, groundY, platW - p * 2, p);
            ctx.fillStyle = "#3c3b4d";
            ctx.fillRect(platX, groundY + p, platW, p);

            // Scrolling moss / grass overhang
            const grassStep = p * 8;
            const grassOffset = wrap(sc, grassStep);
            ctx.fillStyle = "#3f8f63";
            for (let gx = platX - grassOffset; gx < platX + platW + grassStep; gx += grassStep) {
                ctx.fillRect(gx, groundY, p * 2, p);
                ctx.fillRect(gx + p, groundY + p, p, p);
            }
            ctx.fillStyle = "#5ec48a";
            for (let gx = platX - grassOffset; gx < platX + platW + grassStep; gx += grassStep) {
                ctx.fillRect(gx, groundY - 2, p, 2);
            }

            // Scrolling stone brick foundation
            ctx.fillStyle = "#252430";
            ctx.fillRect(platX, groundY + p * 2, platW, p * 3);
            ctx.fillStyle = "#313042";
            ctx.fillRect(platX, groundY + p * 3, platW, p);

            const brickStep = p * 7;
            const brickOffset = wrap(sc, brickStep);
            ctx.fillStyle = "#181721";
            for (let bx = platX - brickOffset; bx < platX + platW + brickStep; bx += brickStep) {
                ctx.fillRect(bx, groundY + p * 2, p, p);
                ctx.fillRect(bx + p * 3, groundY + p * 4, p, p);
            }

            // Scrolling wisteria, spider-lily (red), and sakura flowers along the platform
            const drawFlower = (fx, fy, c1, c2) => {
                ctx.fillStyle = c1;
                ctx.fillRect(fx, fy - p, p, p);
                ctx.fillRect(fx - p, fy, p, p);
                ctx.fillRect(fx + p, fy, p, p);
                ctx.fillStyle = c2;
                ctx.fillRect(fx, fy, p, p);
            };
            const flowerSpan = platW + p * 18;
            drawFlower(platX - p * 6 + wrap(p * 8 - sc, flowerSpan), groundY - p, "#c49bff", "#f7e6ff");
            drawFlower(platX - p * 6 + wrap(platW * 0.42 - sc, flowerSpan), groundY - p, "#d93b4d", "#ff9eab");
            drawFlower(platX - p * 6 + wrap(platW - p * 2 - sc, flowerSpan), groundY - p, "#f7a8be", "#fff0f5");

            // ── 4. Scrolling Foreground Props: Cedar Nezuko Box & Stone Tōrō Lantern ──
            const propSpan = platW + p * 32;

            const boxSprite = [
                ".WWWWWWW.",
                "WLLWWWLWW",
                "WDDRRRDDW",
                "WWDRRRDWW",
                "WWRRRRRWW",
                "WDDRRRDDW",
                "WDDWWWDDW",
                "WWWWWWWWW",
                ".I.....I."
            ];
            const boxX = platX - p * 14 + wrap(platW * 0.14 - sc, propSpan);
            drawSprite(ctx, boxSprite, boxX, groundY - boxSprite.length * p, {
                "W": "#7a5138",
                "L": "#966649",
                "D": "#593824",
                "R": "#c4aa89",
                "I": "#2b2a36"
            }, false, p);

            const flameBright = (t % 4 < 2);
            const lanternX = platX - p * 14 + wrap(platW * 0.86 - sc, propSpan);
            const lanternY = groundY - 14 * p;
            ctx.fillStyle = flameBright ? "rgba(255, 204, 102, 0.22)" : "rgba(255, 179, 71, 0.12)";
            ctx.fillRect(lanternX - p, lanternY + p * 2, p * 9, p * 7);
            ctx.fillStyle = flameBright ? "rgba(255, 224, 138, 0.30)" : "rgba(255, 184, 77, 0.16)";
            ctx.fillRect(lanternX + p, lanternY + p * 3, p * 5, p * 4);
            // Warm light reflection on stone ground below lantern
            ctx.fillStyle = flameBright ? "rgba(255, 204, 102, 0.16)" : "rgba(255, 179, 71, 0.08)";
            ctx.fillRect(lanternX - p * 2, groundY, p * 11, p);

            const lanternSprite = [
                "...S...",
                ".SSSSS.",
                "SSSSSSS",
                ".S" + (flameBright ? "LFL" : "OLO") + "S.",
                ".S" + (flameBright ? "FYF" : "LFL") + "S.",
                ".SSSSS.",
                "..SKS..",
                "..SKS..",
                "..SKS..",
                "..SKS..",
                ".SSSSS.",
                ".SKKKS.",
                "SSSSSSS",
                "SKKKKKS"
            ];
            drawSprite(ctx, lanternSprite, lanternX, lanternY, {
                "S": "#737487",
                "K": "#4f5062",
                "L": "#ffb347",
                "O": "#e0872f",
                "F": "#ffe08a",
                "Y": "#fff8db"
            }, false, p);

            ctx.restore();

            // ── 4. Faithful Reference Pixel-Art Tanjiro & Nezuko ──
            const hopOffset = root.hopFrames > 0 ? Math.sin((root.hopFrames / 5) * Math.PI) * 14 : 0;
            const centerX = Math.floor(w / 2);
            const isPatting = (action === 1);
            const isWaving = (action === 2);
            const isWalking = !isPatting;
            const beat = (t % 4 < 2);
            const patBeat = (t % 2 === 0);
            const sway = (t % 6 < 3) ? 0 : 1;

            // Lean forward slightly into their walking direction (right) so they march instead of crab-walking
            const walkTilt = isWalking ? (beat ? 0.085 : 0.05) : 0.0;

            const gap = isPatting ? 2 : 10;
            const tanjiroW = 19 * p;
            const tX = centerX - tanjiroW - Math.floor(gap / 2);
            const nX = centerX + Math.floor(gap / 2);

            const tBlink = (t % 16 === 0) && !isPatting;
            const tBob = isWalking ? ((beat ? 0 : 1) + hopOffset) : hopOffset;

            // Tanjiro Kamado (transcribed from reference image 1, 19×27)
            const tEye1 = isPatting ? "CC" : (tBlink ? "SS" : "EE");
            const tEyeL = isPatting ? "SS" : (tBlink ? "SS" : "ee");
            const tanjiroRows = [
                ".......RRRR........",
                "......RhhhhRR......",
                ".....RhRRRRhhR.....",
                "....RhRHHHHHRhh....",
                "...RhRHhHHhHRhhR...",
                "..RhHHRSSSSRRRhhR..",
                "..RhHHSSSShRSRhhR..",
                ".RRhHHSSSSRhRRhhRR.",
                "..RHHSSSSShRSRhhR..",
                "..HHRSSSSSSSSSHHR..",
                "...HSS" + tEye1 + "SSSS" + tEye1 + "SSR..",
                "...HSS" + tEye1 + "SSSS" + tEye1 + "SSSR.",
                "...HSS" + tEyeL + "SSSS" + tEyeL + "SSRR.",
                "....HSSSSSSSSSRRR..",
                ".....SSSSSSSSSHR...",
                "....WBGWUUWGBWR....",
                "...GBGUUWWUUGBGG...",
                isPatting ? "..BGBGUUWWUUGBGB..." : "..BGBGUUWWUUGBGBG..",
                isPatting ? ".GBGBGUUWWUUGB....." : ".GBGBGUUWWUUGBGBGB.",
                isPatting ? ".BGBGUUWWWWUUGB...." : ".BGBGUUWWWWUUGBGBG.",
                isPatting ? ".G..B.uuuuuu.B....." : ".G..B.uuuuuu.B..GG.",
                isPatting ? ".S..uUuuuuuuUu....." : ".S..uUuuuuuuUu..S..",
                "....uUUuuuuUUu.....",
                "....uUUu..uUUu.....",
                (isWalking && beat) ? ".....WW....WW......" : "....WW......WW.....",
                (isWalking && beat) ? ".....WW....WW......" : "....WW......WW.....",
                (isWalking && beat) ? ".....RR....RR......" : "....RR......RR....."
            ];

            const tPalette = {
                "R": "#8f242c",
                "h": "#5e1820",
                "H": "#2b0d14",
                "S": "#f7d3ba",
                "E": "#1c0e14",
                "e": "#7d2c42",
                "C": "#4a1f28",
                "W": "#f2f2f7",
                "G": "#42ad8e",
                "B": "#181722",
                "U": "#4d2722",
                "u": "#2b1414"
            };

            const tPivotX = tX + tanjiroW / 2;
            const tPivotY = groundY;
            ctx.save();
            ctx.translate(Math.round(tPivotX), Math.round(tPivotY));
            ctx.rotate(walkTilt);
            drawSprite(ctx, tanjiroRows, -tanjiroW / 2, -tanjiroRows.length * p - tBob, tPalette, false, p);
            ctx.restore();

            // Nezuko Kamado (transcribed from reference image 2, 18×26)
            const nezukoW = 18 * p;
            const nBlink = ((t + 5) % 16 === 0) && !isPatting;
            // Gentle happy squish down on each headpat!
            const nPatSquish = isPatting ? (patBeat ? 2 : 0) : 0;
            const nBob = (isWaving ? (beat ? 4 : 0) : (isPatting ? -nPatSquish : (sway ? 0 : 1))) + hopOffset;

            const nEyeU = isPatting ? "CC" : (nBlink ? "SS" : "EE");
            const nEyeL = isPatting ? "SS" : (nBlink ? "SS" : "ee");
            const nezukoRows = [
                "......HHHHHH......",
                "....HHHHHHHHHH....",
                "...HHhHHHHHHhHH...",
                "...HHHHHhhHHHHH...",
                "..HHHSSSSSSHHPHH..",
                "..HHSSSSSSSSPPP...",
                ".HHSSSSSSSSSSHHH..",
                ".HhSSSSSSSSSSSHHH.",
                ".HhSS" + nEyeU + "SSSS" + nEyeU + "SHhH.",
                ".HhSS" + nEyeU + "SSSS" + nEyeU + "SShH",
                ".HhSS" + nEyeL + "SSSS" + nEyeL + "SHhH.",
                ".HhOOGGGGGGGOOhHh.",
                ".hh..gggggg..WShH.",
                ".hhUU.kKKk.UUhhHH.",
                ".hhUU.kKKk.UUhhhh.",
                "hhhUU.GGGG.UUhhhh.",
                "hh.UURWRWRWUU.hh..",
                "...UYYYYYYYYUU....",
                "..oUURWRWRWUUoo...",
                "..oU.MMMMMM.Uoo...",
                ".oo.KKkKKKKKK.oo..",
                "...KKKKkKKKKKK....",
                "...KKKkkKKKKKK....",
                "...kKKKKKKKKKk....",
                (isWalking ? beat : (nBob % 2 === 0)) ? "....uu....uu......" : "...uu......uu.....",
                (isWalking ? beat : (nBob % 2 === 0)) ? "...kkK....kkK....." : "..kkK......kkK...."
            ];

            const nPalette = {
                "H": "#2b2a2f",
                "h": "#0d0c10",
                "P": "#f29ec4",
                "S": "#f7dfca",
                "E": "#b84a87",
                "e": "#e68cc0",
                "C": "#6e3848",
                "G": "#88a87f",
                "g": "#667a62",
                "O": "#d94a2b",
                "o": "#c75429",
                "K": "#f7bdd8",
                "k": "#fae0ec",
                "W": "#ffffff",
                "R": "#c92424",
                "Y": "#e3b154",
                "U": "#4f332c",
                "u": "#2e1d19",
                "M": "#c78aa6"
            };

            const nPivotX = nX + nezukoW / 2;
            const nPivotY = groundY;
            ctx.save();
            ctx.translate(Math.round(nPivotX), Math.round(nPivotY));
            if (isPatting) {
                // Smol Nezuko bows/crouches happily toward Tanjiro for headpats!
                const crouchScaleY = patBeat ? 0.72 : 0.76;
                ctx.rotate(-0.10);
                ctx.scale(1.02, crouchScaleY);
            } else {
                ctx.rotate(walkTilt * 0.9);
            }
            drawSprite(ctx, nezukoRows, -nezukoW / 2, -nezukoRows.length * p - nBob, nPalette, false, p);
            ctx.restore();

            // ── 5. Natural Short-Arm Head Patting (Smol Nezuko Crouches Down!) ──
            if (isPatting) {
                const patDy = patBeat ? p : 0;
                const crouchH = Math.round(nezukoRows.length * p * (patBeat ? 0.72 : 0.76));
                const handX = nX + 2 * p;
                const handY = groundY - crouchH - p + patDy;

                // Short, natural checkered sleeve straight across from Tanjiro's right shoulder
                const shoulderY = groundY - 12 * p - tBob;
                const armPixels = [
                    [tX + 15 * p, shoulderY, "#181722"],
                    [tX + 16 * p, shoulderY - p, "#42ad8e"],
                    [tX + 17 * p, shoulderY - p * 2, "#181722"],
                    [tX + 18 * p, shoulderY - p * 3, "#42ad8e"],
                    [tX + 19 * p, handY + p, "#181722"],
                    [tX + 20 * p, handY + p, "#42ad8e"]
                ];
                for (let i = 0; i < armPixels.length; i++) {
                    const ap = armPixels[i];
                    ctx.fillStyle = ap[2];
                    ctx.fillRect(Math.round(ap[0]), Math.round(ap[1]), p * 2, p * 2);
                }

                // Compact palm + fingers resting gently on top of smol Nezuko's head
                const handSprite = [
                    "SSSS.",
                    "SSSSS",
                    ".SSS."
                ];
                drawSprite(ctx, handSprite, handX, handY, {
                    "S": "#f7d3ba"
                }, false, p);

                // Tiny gentle pat motion ticks above the hand on the downbeat
                if (patBeat) {
                    ctx.fillStyle = "rgba(255, 224, 138, 0.9)";
                    ctx.fillRect(handX - 2, handY - 3, 2, 3);
                    ctx.fillRect(handX + 10, handY - 3, 2, 3);
                }
            }

            // ── 6. Cute Action Visual Effects ──
            const heartSprite = [
                ".HH.HH.",
                "HHHHHHH",
                ".HHHHH.",
                "..HHH..",
                "...H..."
            ];

            if (isPatting) {
                const hRise1 = (t % 8) * 1.8;
                const hAlpha1 = Math.max(0.25, 1 - (t % 8) / 8);
                drawSprite(ctx, heartSprite, nX + 24, groundY - 33 * p - hRise1, {
                    "H": Qt.rgba(0.96, 0.52, 0.68, hAlpha1).toString()
                }, false, 2);

                const hRise2 = ((t + 4) % 8) * 1.8;
                const hAlpha2 = Math.max(0.25, 1 - ((t + 4) % 8) / 8);
                drawSprite(ctx, heartSprite, tX + 34, groundY - 35 * p - hRise2, {
                    "H": Qt.rgba(0.99, 0.72, 0.82, hAlpha2).toString()
                }, false, 2);
            }

            if (isWaving) {
                const noteY = groundY - 28 * p - (beat ? 4 : 0);
                ctx.fillStyle = "#ffe08a";
                ctx.fillRect(nX + 54, noteY, 3, 9);
                ctx.fillRect(nX + 54, noteY, 6, 3);
                ctx.fillRect(nX + 50, noteY + 7, 5, 4);
            }

            if (root.heartTimer > 0) {
                const alpha = Math.min(1, root.heartTimer / 5);
                const rise = (14 - root.heartTimer) * 2;
                drawSprite(ctx, heartSprite, root.heartX - 7, root.heartY - rise, {
                    "H": Qt.rgba(0.96, 0.52, 0.68, alpha).toString()
                }, false, 3);
            }
        }
    }
}
