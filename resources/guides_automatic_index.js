// Por byAd12.pages.dev

// ==========================================================
// ==========================================================
// MÓDULO PARA AÑADIR AUTOMÁTICAMENTE EL ÍNDICE DE CADA GUÍA

document.addEventListener("DOMContentLoaded", () => {
  const contenedorIndice = document.getElementById("indice-auto");
  const encabezados = document.querySelectorAll("h2, h3, h4");

  if (!contenedorIndice || encabezados.length === 0) return;

  const listaRaiz = document.createElement("ul");
  let listaH2Actual = null;
  let listaH3Actual = null;

  encabezados.forEach((encabezado, index) => {
    let texto = encabezado.textContent.trim();

    if (texto.toLowerCase() === "índice" || texto.toLowerCase() === "indice") {
      return;
    }

    if (!encabezado.id) {
      encabezado.id = texto
        .toLowerCase()
        .normalize("NFD").replace(/[\u0300-\u036f]/g, "")
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/(^-|-$)/g, "") || `seccion-${index}`;
    }

    if (encabezado.tagName === "H4") {
      texto = texto.replace(/:+\s*$/, "");
    }

    const item = document.createElement("li");

    if (encabezado.tagName === "H2") {
      const parrafo = document.createElement("p");
      parrafo.textContent = texto;
      item.appendChild(parrafo);

      listaRaiz.appendChild(item);
      listaH2Actual = item;
      listaH3Actual = null;
    } else {
      const enlace = document.createElement("a");
      enlace.href = `#${encabezado.id}`;
      enlace.textContent = texto;
      item.appendChild(enlace);

      if (encabezado.tagName === "H3" && listaH2Actual) {
        let subLista = listaH2Actual.querySelector("ul");
        if (!subLista) {
          subLista = document.createElement("ul");
          listaH2Actual.appendChild(subLista);
        }
        subLista.appendChild(item);
        listaH3Actual = item;
      } else if (encabezado.tagName === "H4" && listaH3Actual) {
        let subSubLista = listaH3Actual.querySelector("ul");
        if (!subSubLista) {
          subSubLista = document.createElement("ul");
          listaH3Actual.appendChild(subSubLista);
        }
        subSubLista.appendChild(item);
      }
    }
  });

  contenedorIndice.appendChild(listaRaiz);
});

// ==========================================================
// ==========================================================
