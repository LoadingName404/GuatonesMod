const http = require("http");
const https = require("https");

const DISCORD_WEBHOOK = "https://discord.com/api/webhooks/1458107091498831942/u_fOgmF1uhg9QFa9uTzfUt-xeFHFO_TQ_YW4jZtDoLu1Z5g3516r65C776kiMDeJ5XjC";

http.createServer((req, res) => {
    if (req.method !== "POST") {
        res.writeHead(405);
        return res.end();
    }

    let body = "";
    req.on("data", chunk => body += chunk);
    req.on("end", () => {
        console.log("[Relay] recibido:", body);

        const payload = JSON.stringify(JSON.parse(body));

        const request = https.request(DISCORD_WEBHOOK, {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
                "Content-Length": Buffer.byteLength(payload),
                "User-Agent": "GMod-Relay/1.0"
            }
        });

        request.on("error", err => {
            console.error("[Relay] error:", err);
        });

        request.write(payload);
        request.end();

        res.writeHead(200);
        res.end("OK");
    });

}).listen(9001, "127.0.0.1", () => {
    console.log("Relay escuchando en 127.0.0.1:9001");
});
