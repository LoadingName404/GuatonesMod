<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<title>Guatones Mod - Cargando</title>

<style>
html, body {
    margin: 0;
    padding: 0;
    width: 100%;
    height: 100%;
    background: black;
    overflow: hidden;
}

#bg {
    position: absolute;
    top: 50%;
    left: 50%;
    transform: translate(-50%, -50%);
    max-width: 100%;
    max-height: 100%;
}

</style>
</head>

<body>

<img id="bg" src="" alt="Loading">

<audio id="music" autoplay loop></audio>

<script>
(function () {
    const path = window.location.pathname.replace(/^\/|\/$/g, "");
    // ej: terrortown/ttt_clue_se

    const base = "/static/";

    const parts = path.split("/");
    const gamemode = parts[0];
    const map = parts[1];

    const imgElem = document.getElementById("bg");
    const audioElem = document.getElementById("music");

    /* === IMAGEN === */

    const imgMap = base + gamemode + "/" + map + ".jpg";
    const imgGamemodeDefault = base + gamemode + "/default.jpg";
    const imgGlobalDefault = base + "default.jpg";

    imgElem.src = imgMap;

    imgElem.onerror = function () {
        if (imgElem.src !== imgGamemodeDefault) {
            imgElem.src = imgGamemodeDefault;
        } else {
            imgElem.src = imgGlobalDefault;
        }
    };

    /* === AUDIO === */

    const audioMap = base + gamemode + "/" + map + ".ogg";
    const audioGamemodeDefault = base + gamemode + "/default.ogg";
    const audioGlobalDefault = base + "default.ogg";

    audioElem.src = audioMap;
    audioElem.volume = 0.4;

    audioElem.onerror = function () {
        if (audioElem.src !== audioGamemodeDefault) {
            audioElem.src = audioGamemodeDefault;
        } else if (audioElem.src !== audioGlobalDefault) {
            audioElem.src = audioGlobalDefault;
        } else {
            audioElem.remove();
        }
    };

})();
</script>


</body>
</html>