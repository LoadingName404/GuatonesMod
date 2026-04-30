const http  = require("http");
const https = require("https");
const fs    = require("fs");

// ─── Config ────────────────────────────────────────────────────────────────

const WEBHOOKS = {
    status:      "https://discord.com/api/webhooks/1458107091498831942/u_fOgmF1uhg9QFa9uTzfUt-xeFHFO_TQ_YW4jZtDoLu1Z5g3516r65C776kiMDeJ5XjC",
    ttt:         "https://discord.com/api/webhooks/1478446064557359265/npHRBZ3xxp58yQDLqcl-4V8tlYyBA8V0Dw1Sr1AD3o9HRnyIKjKkErS-nZKrZnJKOWqP",
    connections: "https://discord.com/api/webhooks/1478446076162871428/WVWHMDnrkao92i6XRQ-yrzcq2OY6V9r3FKiTyNKbFNXrVRQfDd9-qWoNDa7fHWTU_myc",
    bans:        "https://discord.com/api/webhooks/1493001432717066280/TPVsmk5x1r-nB4_2PgpBKuO8yMmYakHuQnqSTMpBCOkxBsqH2zmbKlG1I_sbBFQOFgjO",
};

const STATE_FILES = { status: "./state_status.json" };
const messageIds  = {};

for (const [key, file] of Object.entries(STATE_FILES)) {
    if (fs.existsSync(file)) {
        try { messageIds[key] = JSON.parse(fs.readFileSync(file)).id; } catch {}
    }
}

function saveMessageId(key, id) {
    if (STATE_FILES[key]) fs.writeFileSync(STATE_FILES[key], JSON.stringify({ id }));
}

// ─── Discord sender ────────────────────────────────────────────────────────

function sendToDiscord(channel, payload, persistent = false) {
    const webhookUrl = WEBHOOKS[channel];
    if (!webhookUrl || webhookUrl.includes("TU_WEBHOOK")) {
        console.warn(`[Relay] Webhook "${channel}" no configurado.`);
        return;
    }

    const data       = JSON.stringify(payload);
    const existingId = persistent ? messageIds[channel] : null;

    if (existingId) {
        const req = https.request(`${webhookUrl}/messages/${existingId}`, {
            method: "PATCH",
            headers: {
                "Content-Type":   "application/json",
                "Content-Length": Buffer.byteLength(data),
                "User-Agent":     "GMod-Relay/1.0",
            },
        }, res => {
            res.resume();
            if (res.statusCode === 404) {
                messageIds[channel] = null;
                sendToDiscord(channel, payload, persistent);
            } else if (res.statusCode === 429) {
                let body = "";
                res.on("data", c => body += c);
                res.on("end", () => {
                    try {
                        const retry = JSON.parse(body).retry_after || 1;
                        console.warn(`[Relay] Rate limit en "${channel}", reintentando en ${retry}s`);
                        setTimeout(() => sendToDiscord(channel, payload, persistent), retry * 1000);
                    } catch {}
                });
            }
        });
        req.on("error", err => console.error(`[Relay] Error PATCH "${channel}": ${err.message}`));
        req.write(data);
        req.end();
        return;
    }

    const req = https.request(`${webhookUrl}?wait=true`, {
        method: "POST",
        headers: {
            "Content-Type":   "application/json",
            "Content-Length": Buffer.byteLength(data),
            "User-Agent":     "GMod-Relay/1.0",
        },
    }, res => {
        let body = "";
        res.on("data", c => body += c);
        res.on("end", () => {
            if (res.statusCode === 429) {
                try {
                    const retry = JSON.parse(body).retry_after || 1;
                    console.warn(`[Relay] Rate limit en "${channel}", reintentando en ${retry}s`);
                    setTimeout(() => sendToDiscord(channel, payload, persistent), retry * 1000);
                } catch {}
                return;
            }
            try {
                const json = JSON.parse(body);
                if (json.id && persistent) {
                    messageIds[channel] = json.id;
                    saveMessageId(channel, json.id);
                }
            } catch {}
        });
    });
    req.on("error", err => console.error(`[Relay] Error POST "${channel}": ${err.message}`));
    req.write(data);
    req.end();
}

// ─── Helpers de formateo ───────────────────────────────────────────────────

function steamIDTo64(steamid) {
    const m = steamid && steamid.match(/^STEAM_\d:(\d):(\d+)$/);
    if (!m) return "?";
    return String(76561197960265728n + BigInt(m[2]) * 2n + BigInt(m[1]));
}

function minutesToString(mins) {
    mins = Math.round(Number(mins) || 0);
    if (mins <= 0) return "Permanente";
    if (mins >= 1440) { const d = Math.floor(mins / 1440); return `${d} ${d === 1 ? "día" : "días"}`; }
    if (mins >= 60)   { const h = Math.floor(mins / 60);   return `${h} ${h === 1 ? "hora" : "horas"}`; }
    return `${mins} min`;
}

function fmtDate(unixTs) {
    if (!unixTs || unixTs <= 0) return "Nunca";
    const d = new Date(unixTs * 1000);
    const p = n => String(n).padStart(2, "0");
    return `${p(d.getDate())}/${p(d.getMonth() + 1)}/${d.getFullYear()} ${p(d.getHours())}:${p(d.getMinutes())}`;
}

function localTs() {
    const d = new Date();
    const p = n => String(n).padStart(2, "0");
    return `[${p(d.getDate())}/${p(d.getMonth() + 1)}/${d.getFullYear()} - ${p(d.getHours())}:${p(d.getMinutes())}:${p(d.getSeconds())}]`;
}

function isoNow() {
    return new Date().toISOString();
}

const ROLE_EMOJI = { 0: "🟢", 1: "🔴", 2: "🔵" };
function roleLabel(role, roleStr) {
    return `${ROLE_EMOJI[role] ?? "⚪"} ${roleStr}`;
}

function fmtRoundTime(secs) {
    const m = Math.floor(secs / 60);
    const s = (secs % 60).toFixed(2).padStart(5, "0");
    return `${String(m).padStart(2, "0")}:${s}`;
}

function chunkLines(lines, max = 1900) {
    const chunks = [];
    let current  = "";
    for (const line of lines) {
        if (!current) {
            current = line;
        } else {
            const candidate = current + "\n" + line;
            if (candidate.length > max) {
                chunks.push(current);
                current = line;
            } else {
                current = candidate;
            }
        }
    }
    if (current) chunks.push(current);
    return chunks;
}

const GAMEMODE_LABELS = {
    cinema_modded:            "Cinema` <:cinema~1:1479553680859467776>",
    deathrun:                 "DeathRun` <:deathrun:1479384533525856387>",
    driveandseek:             "Drive and Seek` <:drs:1477567544096456775>",
    extremefootballthrowdown: "Extreme Football Throwdown` <:eft:1470870082514190369>",
    hideandseek:              "Hide and Seek`",
    melonbomber:              "Melon Bomber` <:mb:1474852077544148992>",
    murder:                   "Murder` <:murder:1466221013867040841>",
    prop_hunt:                "Prop Hunt` <:ph:1466497808348483867>",
    sandbox:                  "Sandbox` <:sandbox:1466180012557205632>",
    stopitslender:            "Stop it, Slender!` <:slender:1466180027350651032>",
    terrortown:               "Trouble in Terrorist Town` <:ttt:1466497752333680854>",
    thehidden:                "The Hidden` <:hdn:1466220005493444628>",
    trashcompactor:           "Trash Compactor` <:trash:1457489674560995482>",
    youtoucheditlast:         "You Touched It Last` <:ytil:1466497785854562478>",
    zombiesurvival:           "Zombie Survival` <:zs:1466220744383008820>",
};

// ─── Formatters ────────────────────────────────────────────────────────────
// Cada formatter recibe `data` (raw de Lua) y devuelve [{ payload, delay }]

function fmtAdminBan(d) {
    const steamid64 = steamIDTo64(d.steamid);
    const lengthMin = d.unban_ts > 0 ? Math.floor((d.unban_ts - d.start_ts) / 60) : 0;
    return [{ delay: 0, payload: {
        embeds: [{
            title:  `🔨 Ban de Admin — ${d.name}`,
            color:  0xE74C3C,
            fields: [
                { name: "Jugador",  value: `\`${d.name}\``,               inline: true  },
                { name: "SteamID", value: `\`${d.steamid}\``,             inline: true  },
                { name: "Admin",   value: `\`${d.admin}\``,               inline: true  },
                { name: "Razón",   value: `\`${d.reason}\``,              inline: false },
                { name: "Duración",value: `\`${minutesToString(lengthMin)}\``, inline: true  },
                { name: "Expira",  value: `\`${fmtDate(d.unban_ts)}\``,   inline: true  },
            ],
            footer:    { text: `SteamID64: ${steamid64}` },
            timestamp: isoNow(),
        }],
    }}];
}

function fmtAdminUnban(d) {
    const steamid64 = steamIDTo64(d.steamid);
    return [{ delay: 0, payload: {
        embeds: [{
            title:  `✅ Unban — ${d.steamid}`,
            color:  0x2ECC71,
            fields: [
                { name: "SteamID", value: `\`${d.steamid}\``,    inline: true },
                { name: "Por",     value: `\`${d.admin_name}\``, inline: true },
            ],
            footer:    { text: `SteamID64: ${steamid64}` },
            timestamp: isoNow(),
        }],
    }}];
}

function fmtConnectRequest(d) {
    return [{ delay: 0, payload: {
        content: `📡 **${d.name}** solicitó conexión\n\`${localTs()}\` | SteamID64: \`${d.steamid64}\` | IP: \`${d.ip}\``,
    }}];
}

function fmtPlayerJoin(d) {
    return [{ delay: 0, payload: {
        content: `✅ **${d.nick}** entró al servidor\n\`${localTs()}\` | \`${d.steamid}\` | \`${d.ip}\``,
    }}];
}

function fmtPlayerDisconnect(d) {
    return [{ delay: 0, payload: {
        content: `❌ **${d.nick}** se desconectó\n\`${localTs()}\` | \`${d.steamid}\``,
    }}];
}

function fmtStatusUpdate(d) {
    if (d.offline) {
        return [{ delay: 0, payload: { content: "🔴 **Servidor GMod OFFLINE**" } }];
    }
    const gmLabel = GAMEMODE_LABELS[d.gamemode] || `${d.gamemode}\``;
    return [{ delay: 0, payload: {
        content:
            "🟢 **Servidor GMod ONLINE**\n" +
            `Mapa: \`${d.map}\`\n` +
            `Modo: \`${gmLabel}\n` +
            `Jugadores: **${d.players}/${d.maxplayers}**`,
    }}];
}

function fmtRoundEnd(d) {
    const resultMap = {
        0: "⬛ Sin resultado",
        1: "🟢 Ganan los Inocentes",
        2: "🔴 Ganan los Traidores",
        3: "🟡 Gana el Jester",
    };
    const header = `**Ronda #${d.round_num} terminada — ${resultMap[d.result] ?? `Resultado: ${d.result}`}**`;
    const lines  = [header];

    for (const e of (d.events || [])) {
        const t = `\`${fmtRoundTime(e.t)}\``;
        if (e.evt === "dmg") {
            lines.push(`${t} DMG: **${e.an}** [${roleLabel(e.ar, e.ars)}] → **${e.vn}** [${roleLabel(e.vr, e.vrs)}] por **${e.dmg}** dmg`);
        } else if (e.evt === "kill") {
            lines.push(`${t} ☠️ KILL: **${e.an}** [${roleLabel(e.ar, e.ars)}] eliminó a **${e.vn}** [${roleLabel(e.vr, e.vrs)}] con \`${e.wep}\``);
        } else if (e.evt === "kill_world") {
            lines.push(`${t} ☠️ KILL: **${e.vn}** [${roleLabel(e.vr, e.vrs)}] murió (mundo/trampa)`);
        }
    }

    return chunkLines(lines).map((chunk, i) => ({
        delay:   i * 500,
        payload: { content: (i > 0 ? "*(continuacion)*\n" : "") + chunk },
    }));
}

const FORMATTERS = {
    admin_ban:         fmtAdminBan,
    admin_unban:       fmtAdminUnban,
    connect_request:   fmtConnectRequest,
    player_join:       fmtPlayerJoin,
    player_disconnect: fmtPlayerDisconnect,
    status_update:     fmtStatusUpdate,
    round_end:         fmtRoundEnd,
};

// ─── HTTP server ───────────────────────────────────────────────────────────

http.createServer((req, res) => {
    if (req.method !== "POST") { res.writeHead(405); return res.end(); }

    let body = "";
    req.on("data", c => body += c);
    req.on("end", () => {
        try {
            const { channel, type, data, payload, persistent } = JSON.parse(body);
            if (!channel) { res.writeHead(400); return res.end("Missing channel"); }

            if (type !== undefined && data !== undefined) {
                // Nuevo formato: Lua envía datos crudos, relay formatea
                const fmt = FORMATTERS[type];
                if (!fmt) { res.writeHead(400); return res.end(`Unknown type: ${type}`); }
                for (const { payload: p, delay } of fmt(data)) {
                    setTimeout(() => sendToDiscord(channel, p, persistent === true), delay);
                }
            } else if (payload) {
                // Formato legado: payload ya construido (ttt_karma_progressive_ban, etc.)
                sendToDiscord(channel, payload, persistent === true);
            } else {
                res.writeHead(400); return res.end("Missing type+data or payload");
            }

            res.writeHead(200); res.end("OK");
        } catch {
            res.writeHead(400); res.end("Bad JSON");
        }
    });

    req.on("error", err => console.error(`[Relay] Error en request entrante: ${err.message}`));

}).listen(9001, "127.0.0.1", () => {
    console.log("[Relay] Escuchando en 127.0.0.1:9001");
    console.log("[Relay] Canales:", Object.keys(WEBHOOKS).join(", "));
});

process.on("uncaughtException",  err    => console.error(`[Relay] uncaughtException: ${err.message}`));
process.on("unhandledRejection", reason => console.error(`[Relay] unhandledRejection: ${reason}`));
