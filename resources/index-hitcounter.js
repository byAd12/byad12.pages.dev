// Por byAd12.pages.dev

// ==========================================================
// ==========================================================
// MÓDULO PARA AÑADIR UN CONTADOR DE VISITAS EN INDEX.HTML
// 
if (window.location.hostname !== '127.0.0.1' && window.location.hostname !== 'localhost') {
    const img = document.createElement('img');
    img.src = "https://hitscounter.dev/api/hit?url=https%3A%2F%2Fbyad12.pages.dev%2F&label=VISITAS&icon=github&color=%237cfb2d&message=&style=social&tz=UTC";
    img.alt = "API contador de visitas";
    document.getElementById('widget-contador').appendChild(img);
} else {
    const texto = document.createElement('span');
    texto.textContent = "Versión no publicada";
    document.getElementById('widget-contador').appendChild(texto);
    document.getElementById('widget-contador').style.setProperty('user-select', 'text', 'important');
}

// ==========================================================
// ==========================================================
