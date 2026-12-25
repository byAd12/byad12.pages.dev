// Por byAd12.pages.dev

// ==========================================================
// ==========================================================
// MÓDULO PARA AÑADIR AUTOMÁTICAMENTE EL ÍNDICE DE CADA GUÍA

document.addEventListener("DOMContentLoaded", () => {
  const contenedorIndice = document.getElementById("indice-auto");
  const encabezados = Array.from(document.querySelectorAll("h2, h3, h4"));

  if (!contenedorIndice || encabezados.length === 0) return;

  const raiz = document.createElement("div");
  raiz.className = "indice-automatico";
  let bloqueH2 = null;
  let bloqueH3 = null;

  encabezados.forEach((encabezado, index) => {
    const textoOriginal = encabezado.textContent.trim();

    if (textoOriginal.toLowerCase() === "índice" || textoOriginal.toLowerCase() === "indice") {
      return;
    }

    if (!encabezado.id) {
      encabezado.id = textoOriginal
        .toLowerCase()
        .normalize("NFD").replace(/[\u0300-\u036f]/g, "")
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/(^-|-$)/g, "") || `seccion-${index}`;
    }

    let texto = textoOriginal;
    if (encabezado.tagName === "H4") {
      texto = texto.replace(/:+\s*$/, "");
    }

    if (encabezado.tagName === "H2") {
      bloqueH2 = document.createElement("details");
      bloqueH2.className = "indice-h2";

      const resumen = document.createElement("summary");
      resumen.textContent = texto;
      bloqueH2.appendChild(resumen);
      raiz.appendChild(bloqueH2);
      bloqueH3 = null;
      return;
    }

    if (encabezado.tagName === "H3") {
      const siguienteEsH4 = encabezados[index + 1]?.tagName === "H4";

      if (siguienteEsH4) {
        bloqueH3 = document.createElement("details");
        bloqueH3.className = "indice-h3";

        const resumen = document.createElement("summary");
        const enlace = document.createElement("a");
        enlace.href = `#${encabezado.id}`;
        enlace.textContent = texto;
        resumen.appendChild(enlace);
        bloqueH3.appendChild(resumen);
      } else {
        bloqueH3 = document.createElement("div");
        bloqueH3.className = "indice-h3";

        const enlace = document.createElement("a");
        enlace.href = `#${encabezado.id}`;
        enlace.textContent = texto;
        bloqueH3.appendChild(enlace);
      }

      (bloqueH2 || raiz).appendChild(bloqueH3);
      return;
    }

    if (encabezado.tagName === "H4") {
      const enlace = document.createElement("a");
      enlace.className = "indice-h4";
      enlace.href = `#${encabezado.id}`;
      enlace.textContent = texto;
      (bloqueH3?.tagName === "DETAILS" ? bloqueH3 : (bloqueH2 || raiz)).appendChild(enlace);
    }
  });

  if (/nmap\.html$/i.test(window.location.pathname)) {
    document.querySelectorAll("tr.Titulo th").forEach((titulo, index) => {
      const texto = titulo.textContent.trim();
      if (!texto) return;

      if (!titulo.id) {
        titulo.id = texto
          .toLowerCase()
          .normalize("NFD").replace(/[\u0300-\u036f]/g, "")
          .replace(/[^a-z0-9]+/g, "-")
          .replace(/(^-|-$)/g, "") || `nmap-titulo-${index}`;
      }

      const enlace = document.createElement("a");
      enlace.className = "indice-nmap-titulo";
      enlace.href = `#${titulo.id}`;
      enlace.textContent = texto;
      raiz.appendChild(enlace);
    });
  }

  contenedorIndice.appendChild(raiz);

  const enlacesIndice = Array.from(raiz.querySelectorAll("a"));

  const actualizarEnlaceActivo = () => {
    enlacesIndice.forEach((enlace) => {
      enlace.removeAttribute("aria-current");
    });

    const enlaceActivo = enlacesIndice.find((enlace) => enlace.hash === window.location.hash);
    if (enlaceActivo) {
      enlaceActivo.setAttribute("aria-current", "location");
      let desplegable = enlaceActivo.closest("details");
      while (desplegable) {
        desplegable.setAttribute("open", "");
        desplegable = desplegable.parentElement?.closest("details") || null;
      }
    }
  };

  enlacesIndice.forEach((enlace) => {
    enlace.addEventListener("click", () => {
      enlacesIndice.forEach((otroEnlace) => otroEnlace.removeAttribute("aria-current"));
      enlace.setAttribute("aria-current", "location");
    });
  });

  window.addEventListener("hashchange", actualizarEnlaceActivo);
  actualizarEnlaceActivo();
});

// ==========================================================
// ==========================================================
