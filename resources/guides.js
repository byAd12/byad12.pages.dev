// Por byAd12.pages.dev

// ==========================================================
// ==========================================================
// FUNCIONES PARA OCULTAR ELEMENTOS

const displayOriginal = new Map();

function guardarDisplayOriginal(elemento) {
    if (elemento && !displayOriginal.has(elemento)) {
        displayOriginal.set(elemento, elemento.style.display);
    }
}

function restaurarDisplay(elemento) {
    if (!elemento) return;
    elemento.style.display = displayOriginal.get(elemento) ?? "";
}

function actualizarBotonIndice() {
    const boton = document.getElementById("ocultar_indice_boton");
    if (!boton) return;
    const oculto = new URLSearchParams(window.location.search).has('ocultar-indice');
    boton.textContent = oculto ? "Mostrar índice" : "Ocultar índice";
}

function aplicarOcultarIndice() {
    const indice = document.getElementById("indice_lateral");
    guardarDisplayOriginal(indice);
    if (indice) indice.style.display = "none";

    const url = new URL(window.location);
    url.searchParams.set('ocultar-indice', 'true');
    window.history.pushState({}, '', url);
    actualizarBotonIndice();
}

function mostrarIndice() {
    const indice = document.getElementById("indice_lateral");
    restaurarDisplay(indice);

    const url = new URL(window.location);
    url.searchParams.delete('ocultar-indice');
    window.history.pushState({}, '', url);
    actualizarBotonIndice();
}

function ocultar_indice() {
    const urlParams = new URLSearchParams(window.location.search);
    if (urlParams.has('ocultar-indice')) { mostrarIndice(); }
    else { aplicarOcultarIndice(); }
}

function crearBotonMostrarMenu() {
    if (document.getElementById("mostrar_menu_boton")) return;
    const boton = document.createElement("button");
    boton.id = "mostrar_menu_boton";
    boton.type = "button";
    boton.textContent = "Mostrar menú";
    boton.onclick = ocultar_menu;
    Object.assign(boton.style, {
        position: "fixed", top: "20px", right: "20px", zIndex: "10000",
        padding: "10px 14px", border: "none", borderRadius: "10px",
        backgroundColor: "rgb(29, 30, 30)", color: "#e9e9e9",
        cursor: "pointer", fontSize: "16px"
    });
    document.body.appendChild(boton);
}

function aplicarOcultarMenu() {
    const menu = document.getElementById("menu_bar");
    const translate = document.querySelector(".gtranslate_wrapper");
    guardarDisplayOriginal(menu);
    guardarDisplayOriginal(translate);
    if (menu) menu.style.display = "none";
    if (translate) translate.style.display = "none";

    const url = new URL(window.location);
    url.searchParams.set('ocultar-menu', 'true');
    window.history.pushState({}, '', url);
    crearBotonMostrarMenu();
}

function mostrarMenu() {
    const menu = document.getElementById("menu_bar");
    const translate = document.querySelector(".gtranslate_wrapper");
    restaurarDisplay(menu);
    restaurarDisplay(translate);

    const url = new URL(window.location);
    url.searchParams.delete('ocultar-menu');
    window.history.pushState({}, '', url);
    document.getElementById("mostrar_menu_boton")?.remove();
}

function ocultar_menu() {
    const urlParams = new URLSearchParams(window.location.search);
    if (urlParams.has('ocultar-menu')) { mostrarMenu(); }
    else { aplicarOcultarMenu(); }
}

// ==========================================================
// ==========================================================
// VER PARÁMETROS DE LA URL PARA OCULTAR ELEMENTOS

window.addEventListener('DOMContentLoaded', (event) => {
    const urlParams = new URLSearchParams(window.location.search);
    if (urlParams.has('ocultar-indice')) { aplicarOcultarIndice(); }
    else { actualizarBotonIndice(); }
    if (urlParams.has('ocultar-menu')) { aplicarOcultarMenu(); }
});

// ==========================================================
// ==========================================================
// IMPRIMIR LA PÁGINA SI SE INDICA "?print=true"

function compartir() {
    const url = new URL(window.location.href);
    url.searchParams.set('print', 'true');
    const guideUrl = url.toString();

    if (navigator.share) {
        navigator.share({title: document.title, text: 'Descargar en formato PDF', url: guideUrl
        }).catch((err) => {
            if (err.name !== 'AbortError') { copiarAlPortapapeles(guideUrl); }
        });
    } else { copiarAlPortapapeles(guideUrl); }
}

function copiarAlPortapapeles(texto) {
    if (navigator.clipboard) {
        navigator.clipboard.writeText(texto)
            .then(() => alert('Enlace copiado al portapapeles:\n' + texto))
            .catch(() => prompt('Copia este enlace manualmente:', texto));
    } else { prompt('Copia este enlace manualmente:', texto); }
}

window.addEventListener('DOMContentLoaded', () => {
    const urlParams = new URLSearchParams(window.location.search);
    if (urlParams.get('print') === "true") {
        window.print();
    }
});

// ==========================================================
// ==========================================================
// COPIAR CONTENIDO DE .codigo

function iniciarCopiarCodigo() {
  const elementosCodigo = document.querySelectorAll('pre');

  elementosCodigo.forEach(elemento => {
    const codigoTexto = elemento.innerText;
    elemento.style.position = 'relative';

    const botonCopiar = document.createElement('span');
    botonCopiar.innerHTML = '📋';
    botonCopiar.title = 'Copiar / Copy';

    Object.assign(botonCopiar.style, {position: 'absolute', top: '8px', right: '8px', cursor: 'pointer', opacity: '0', transition: 'opacity 0.2s ease', userSelect: 'none', fontSize: '16px', zIndex: '2'} );

    elemento.appendChild(botonCopiar);
    elemento.addEventListener('mouseenter', () => { botonCopiar.style.opacity = '1'; });
    elemento.addEventListener('mouseleave', () => { botonCopiar.style.opacity = '0'; });

    botonCopiar.addEventListener('click', (e) => {
      e.stopPropagation();

      navigator.clipboard.writeText(codigoTexto)
        .then(() => {
          const elementoColor = elemento.closest('td') ? elemento.querySelector('code') ?? elemento : elemento;
          elementoColor.style.borderLeftColor = '#7cfb2d';
          setTimeout(() => { elementoColor.style.borderLeftColor = ''; }, 250);
        })
        .catch(err => {
          console.error("Error al copiar al portapapeles", err);
        });
    });
  });
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", iniciarCopiarCodigo, {once: true});
} else {
  iniciarCopiarCodigo();
}

// ==========================================================
// ==========================================================
// Cambiar el color de body

let originalColors = new Map();

function aplicarColor(c){
    const body = document.body;
    if (!body) return;

    let r = parseInt(c.substring(1,3),16),
        g = parseInt(c.substring(3,5),16),
        b = parseInt(c.substring(5,7),16);
    let brillo = r*0.299 + g*0.587 + b*0.114;
    body.style.backgroundColor = c;
    document.documentElement.style.setProperty("--color-fondo", c);
    body.querySelectorAll("*:not(.codigo, pre, code, code *, .menu_bar *)").forEach(e=>{
        if(!originalColors.has(e)) originalColors.set(e,getComputedStyle(e).color);
        e.style.color = brillo < 50 ? originalColors.get(e) : (brillo>128?"black":"white");
    });
    localStorage.setItem("navColor", c);
}

function iniciarCambioColorNav() {
    const input = document.getElementById("NavColorCambiar2");
    if (!input) return;
    input.addEventListener("input", ()=>aplicarColor(input.value));
    let c = localStorage.getItem("navColor");
    if(c){ input.value=c; aplicarColor(c); }
}

if (document.readyState === "loading") { document.addEventListener("DOMContentLoaded", iniciarCambioColorNav, {once: true}); }
else { iniciarCambioColorNav(); }

// ==========================================================
// ==========================================================
// Para el carrusel de imágenes

let indices = { server: 0, cliente: 0 };
let carruselActivo = null;

function moverImagenes(direccion, carrusel = null) {
    const carruseles = carrusel ? [carrusel] : ["server", "cliente"];
    carruseles.forEach(c => {
        const imagenes = document.getElementById(`carrusel_imagenes-${c}`);
        const totalImagenes = imagenes.querySelectorAll(".carrusel_imagen").length;
        indices[c] = (indices[c] + direccion + totalImagenes) % totalImagenes;
        imagenes.style.transform = `translateX(${-indices[c] * 100}%)`;
    });
}

function agrandarImagen(imagen) {
    const fondo = document.getElementById("fondo-agrandado");
    fondo.style.display = "block";
    carruselActivo = imagen.closest(".carrusel_imagenes").id.replace("carrusel_imagenes-", "");

    const imagenAgrandada = document.createElement("img");
    imagenAgrandada.classList.add("carrusel_imagen-agrandada");
    imagenAgrandada.src = imagen.src;
    imagenAgrandada.onclick = cerrarImagen;
    document.body.appendChild(imagenAgrandada);

    const imagenes = document.querySelectorAll(`#carrusel_imagenes-${carruselActivo} .carrusel_imagen`);
    indices[carruselActivo] = Array.from(imagenes).indexOf(imagen);
}

function cerrarImagen() {
    const fondo = document.getElementById("fondo-agrandado");
    fondo.style.display = "none";
    document.querySelector(".carrusel_imagen-agrandada")?.remove();
    carruselActivo = null;
}

document.addEventListener("keydown", e => {
    if (carruselActivo) {
        if (e.key === "ArrowLeft") moverImagenEnAgrandado(-1);
        if (e.key === "ArrowRight") moverImagenEnAgrandado(1);
    } else {
        if (e.key === "ArrowLeft") moverImagenes(-1);
        if (e.key === "ArrowRight") moverImagenes(1);
    }
});

function moverImagenEnAgrandado(direccion) {
    const imagenes = document.querySelectorAll(`#carrusel_imagenes-${carruselActivo} .carrusel_imagen`);
    const totalImagenes = imagenes.length;

    indices[carruselActivo] = (indices[carruselActivo] + direccion + totalImagenes) % totalImagenes;
    const nuevaImagen = imagenes[indices[carruselActivo]];

    const imagenAgrandada = document.querySelector(".carrusel_imagen-agrandada");
    if (imagenAgrandada) imagenAgrandada.src = nuevaImagen.src;
}

// ==========================================================
// ==========================================================
// Insertar estilos solo cuando se imprima la página

window.addEventListener("beforeprint", (event) => {
    const binaryString = atob('QWRyacOhbiBMLiBHLiBQLg==');
    const bytes = new Uint8Array(binaryString.length);
    for (let i = 0; i < binaryString.length; i++) {
        bytes[i] = binaryString.charCodeAt(i);
    }
    const decoder = new TextDecoder();
    
    document.getElementById("Creditos_Inicio").classList.remove("Oculto");
    document.getElementById("Creditos_Inicio").classList.add("Visible");
    document.getElementById("Creditos_Inicio").innerHTML = decoder.decode(bytes);

    document.getElementById("SaltImagen").src = "../img/guides/hash/salt_dark.png";
});

window.addEventListener("afterprint", (event) => {
    document.getElementById("Creditos_Inicio").classList.remove("Visible");
    document.getElementById("Creditos_Inicio").classList.add("Oculto");
    document.getElementById("Creditos_Inicio").innerHTML = "";

    document.getElementById("SaltImagen").src = "../img/guides/hash/salt_light.png";
});

// ==========================================================
// ==========================================================
