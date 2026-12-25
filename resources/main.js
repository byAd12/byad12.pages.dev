// Por byAd12.pages.dev

// ==========================================================
// ==========================================================
// TRADUCCIÓN - gtranslate.io

window.gtranslateSettings = {"default_language":"es","native_language_names":true,"detect_browser_language":true,"languages":["es","de","gl","en","ru"],"wrapper_selector":".gtranslate_wrapper","flag_size":24}

function googleTranslateElementInit() {
    new google.translate.TranslateElement({
        pageLanguage: 'es',
        includedLanguages: 'en,es,gl,de',
        layout: google.translate.TranslateElement.InlineLayout.HORIZONTAL
    }, 'google_translate_element');
}

function translatePage(language) {
    var iframe = document.querySelector('iframe.goog-te-menu-frame');
    if (iframe) {
        var iframeDocument = iframe.contentDocument || iframe.contentWindow.document;
        var langSelector = iframeDocument.querySelector('.goog-te-menu2-item span.text:contains("' + language + '")');
        if (langSelector) {
            langSelector.click();
        }
    }
}
function waitForTranslate() {
    var interval = setInterval(function() {
        var iframe = document.querySelector('iframe.goog-te-menu-frame');
        if (iframe) {
            clearInterval(interval);
            document.getElementById('google_translate_element').style.display = 'none';
        }
    }, 500);
}
document.addEventListener('DOMContentLoaded', waitForTranslate);

// ==========================================================
// ==========================================================
// Añadir el contenido de gpg key al <object> mediante HTML
// para que coja el color blanco del texto en todos los 
// navegadores

function anadir_texto_gpg() {
    estilos = `<style>
    ::-webkit-scrollbar{width: 10px; background-color: black;}
    ::-webkit-scrollbar-thumb{background-color: gray; background-clip: padding-box; border-radius: 20px; border: 4px solid transparent;}
    ::-webkit-scrollbar-thumb:hover{background-color: gray; border: 2px solid transparent;}
</style>`;
    fetch('../gpg.txt')
    .then(r => r.text())
    .then(texto => {
        const obj = document.getElementById('visor-clave-gpg');
        if (obj) {
            obj.addEventListener('load', () => {
                const doc = obj.contentDocument || obj.contentWindow.document;
                doc.open();
                doc.write(`<html><head>${estilos}</head><body style="background: black; color: white; font-family: monospace; white-space: pre; padding: 10px 5px;">${texto.replace(/</g, "&lt;")}</body></html>`);
                doc.close();
            });

            obj.data = 'about:blank';
        }
    });
}

document.addEventListener('DOMContentLoaded', anadir_texto_gpg);

// ==========================================================
// ==========================================================
// Enseñar información sobre las guías

async function datos_guias() {
    const guias = document.querySelectorAll('.BlogEntradas > a');
    let contador_activos = 0;
    let primeraGuiaVisible = null;

    guias.forEach(link => {
        if (!link.classList.contains('oculto')) {
            contador_activos++;
            if (!primeraGuiaVisible) {
                primeraGuiaVisible = link;
            }
        }
    });

    if (document.getElementById("InformacionGuiasVisibles")){ document.getElementById("InformacionGuiasVisibles").innerText = contador_activos; }

    if (document.getElementById("InformacionGuiasUltimaFecha")){
        const contenedorFecha = document.getElementById("InformacionGuiasUltimaFecha");
        
        if (primeraGuiaVisible) {
            const fechaTxt = primeraGuiaVisible.querySelector('div p.fecha');
            contenedorFecha.innerText = fechaTxt ? fechaTxt.innerText : "--";
        } else {
            contenedorFecha.innerText = "(sin datos)";
        }
    }

    try {
        const res = await fetch(`https://api.github.com/repos/byAd12/byad12.pages.dev/contents/g`);
        if (!res.ok) throw new Error("Error al consultar la API de GitHub");
        
        const items = await res.json();
        //const InformacionGuiasTotal = (items.filter(item => item.type === "file").length - 1);
        const InformacionGuiasTotal = (items.filter(item => item.type === "file").length);

        // Ahora ambos valores están disponibles y definidos
        if (document.getElementById("InformacionGuiasTotal")){ document.getElementById("InformacionGuiasTotal").innerText = InformacionGuiasTotal; }
        if (document.getElementById("InformacionGuiasOcultas")){ document.getElementById("InformacionGuiasOcultas").innerText = InformacionGuiasTotal - contador_activos; }

    } catch (err) {
        console.error("No se pudo obtener el total:", err);
        if (document.getElementById("InformacionGuiasOcultas")){ document.getElementById("InformacionGuiasOcultas").innerText = "--"; }
    }

    if (document.getElementById("InformacionCategorias")){ document.getElementById("InformacionCategorias").innerText = document.querySelectorAll(".Nivel1_categoria").length; }

}

document.addEventListener('DOMContentLoaded', datos_guias);

// ==========================================================
// ==========================================================
// Ocultar entradas del blog o enseñarlas mediante el índice

let estado_Otro = true;
let estado_SMR = true;
let estado_ASIR = true;

function actualizar_visibilidad_categorias() {
    const links = document.querySelectorAll('.BlogEntradas > a');

    links.forEach(link => {
        const entradaDiv = link.querySelector('.Entrada');
        if (!entradaDiv) return;

        if (entradaDiv.classList.contains('Color0')) {
            if (estado_Otro) {
                link.classList.remove('oculto');
            } else {
                link.classList.add('oculto');
            }
        }

        if (entradaDiv.classList.contains('Color1')) {
            if (estado_SMR) {
                link.classList.remove('oculto');
            } else {
                link.classList.add('oculto');
            }
        }

        if (entradaDiv.classList.contains('Color2')) {
            if (estado_ASIR) {
                link.classList.remove('oculto');
            } else {
                link.classList.add('oculto');
            }
        }

    });

    datos_guias();
}

function editar_Otro() {
    const boton = document.getElementById("editar_Otro");
    estado_Otro = !estado_Otro;

    if (estado_Otro) {
        boton.style.textDecoration = "none";
        boton.style.color = "white";
    } else {
        boton.style.textDecoration = "line-through";
        boton.style.color = "rgb(228, 196, 196)";
    }

    actualizar_visibilidad_categorias();
}

function editar_SMR() {
    const boton = document.getElementById("editar_SMR");
    estado_SMR = !estado_SMR;

    if (estado_SMR) {
        boton.style.textDecoration = "none";
        boton.style.color = "white";
    } else {
        boton.style.textDecoration = "line-through";
        boton.style.color = "rgb(228, 196, 196)";
    }

    actualizar_visibilidad_categorias();
}

function editar_ASIR() {
    const boton = document.getElementById("editar_ASIR");
    estado_ASIR = !estado_ASIR;

    if (estado_ASIR) {
        boton.style.textDecoration = "none";
        boton.style.color = "white";
    } else {
        boton.style.textDecoration = "line-through";
        boton.style.color = "rgb(228, 196, 196)";
    }

    actualizar_visibilidad_categorias();
}

function editar_personal() {
    const links = document.querySelectorAll('.BlogEntradas > a');
    const boton = document.getElementById("editar_personal");

    let algunoVisible = false;

    links.forEach(link => {
        const entradaDiv = link.querySelector('.Entrada');
        if (!entradaDiv || !entradaDiv.classList.contains('Color0')) return;

        link.classList.toggle('oculto');

        if (!link.classList.contains('oculto')) {
            algunoVisible = true;
        }
    });

    if (algunoVisible) {
        boton.style.textDecoration = "none";
        boton.style.color = "white";
    } else {
        boton.style.textDecoration = "line-through";
        boton.style.color = "rgb(228, 196, 196)";
    }
    datos_guias();
}

function editar_boton_filtros_avanzados() {
    const links = document.querySelectorAll('.filtro_boton');
    const boton = document.getElementById("editar_boton_filtros_avanzados");

    const filtrosYaVisibles = Array.from(links).some(link => !link.classList.contains('oculto'));

    if (!filtrosYaVisibles) {
        document.getElementById("editar_ASIR").disabled = false;
        document.getElementById("editar_SMR").disabled = false;
        resetearFiltrosYEstilos();
        links.forEach(link => link.classList.remove('oculto'));
        ocultarExpandido.forEach(link => link.classList.add('oculto'));
        boton.style.color = "#7cfb2d";
    } else {
        document.getElementById("editar_ASIR").disabled = true;
        document.getElementById("editar_SMR").disabled = true;
        links.forEach(link => link.classList.add('oculto'));
        ocultarExpandido.forEach(link => link.classList.remove('oculto'));
        boton.style.color = "white";
        resetearFiltrosYEstilos();
    }
    datos_guias();
}


function editar_filtro_servicio_directorio() {
    toggleFiltro('filtro_servicio_directorio', 'editar_filtro_servicio_directorio');
}

function editar_filtro_compartir_recursos() {
    toggleFiltro('filtro_compartir_recursos', 'editar_filtro_compartir_recursos');
}

function editar_filtro_lenguaje_marcas() {
    toggleFiltro('filtro_lenguaje_marcas', 'editar_filtro_lenguaje_marcas');
}

function editar_filtro_redes() {
    toggleFiltro('filtro_redes', 'editar_filtro_redes');
}

function editar_filtro_linux() {
    toggleFiltro('filtro_linux', 'editar_filtro_linux');
}

function editar_filtro_bbdd() {
    toggleFiltro('filtro_bbdd', 'editar_filtro_bbdd');
}

function editar_filtro_servicios_linux() {
    toggleFiltro('filtro_servicios_linux', 'editar_filtro_servicios_linux');
}

function editar_filtro_seguridad() {
    toggleFiltro('filtro_seguridad', 'editar_filtro_seguridad');
}

function toggleFiltro(claseFiltro, idBoton) {
    const links = document.querySelectorAll('.BlogEntradas > a');
    const boton = document.getElementById(idBoton);
    let algunoVisible = false;

    links.forEach(link => {
        const entradaDiv = link.querySelector('.Entrada');
        if (!entradaDiv || !entradaDiv.classList.contains(claseFiltro)) return;

        link.classList.toggle('oculto');

        if (!link.classList.contains('oculto')) {
            algunoVisible = true;
        }
    });

    if (algunoVisible) {
        boton.style.textDecoration = "none";
        boton.style.color = "white";
    } else {
        boton.style.textDecoration = "line-through";
        boton.style.color = "rgb(228, 196, 196)";
    }
    datos_guias();
}


function resetearFiltrosYEstilos() {
    document.querySelectorAll('.BlogEntradas > a').forEach(link => link.classList.remove('oculto'));

    const botonesPrincipales = [
        document.getElementById("editar_ASIR"),
        document.getElementById("editar_SMR"),
        document.getElementById("editar_personal")
    ];

    const botonesAvanzados = document.querySelectorAll('.filtro_boton');
    const todosLosBotones = [...botonesPrincipales, ...botonesAvanzados];
    
    todosLosBotones.forEach(boton => {
        if (boton) {
            boton.style.textDecoration = "none";
            boton.style.color = "white";
        }
    });
}

// ==========================================================
// ==========================================================
// Para colapsar el menú

document.addEventListener('DOMContentLoaded', function() {
    const toggle = document.querySelector('.menu_toggle');
    const menuBar = document.querySelector('.Seccion_Barra_Navegacion');

    toggle.addEventListener('click', function() {
        menuBar.classList.toggle('active');
    });
});

// ==========================================================
// ==========================================================
// Hover por palabra en los títulos

document.addEventListener('DOMContentLoaded', function() {
    const var1 = document.querySelectorAll(".proyectoH2Separar");
    var1.forEach(elemento => {
        const palabras = elemento.innerText.split(" ");
        elemento.innerHTML = palabras.map(p => `<span>${p}</span>`).join(" ");
    });
});

// ==========================================================
// ==========================================================
// Insertar e-mail en los enlaces

document.addEventListener('DOMContentLoaded', function() {
    const binaryString = atob('YWRnaW1lbmV6cEBnbWFpbC5jb20=');
    const bytes = new Uint8Array(binaryString.length);
    for (let i = 0; i < binaryString.length; i++) {
        bytes[i] = binaryString.charCodeAt(i);
    }
    const decoder = new TextDecoder();
    
    if (document.getElementById("EmailBoton")){ document.getElementById("EmailBoton").href = 'mailto:' + decoder.decode(bytes); }
    if (document.getElementById("EmailBoton2")){ 
        document.getElementById("EmailBoton2").href = 'mailto:' + decoder.decode(bytes); 
        document.getElementById("EmailBoton2").text = decoder.decode(bytes).replaceAll("@", " [at] ").replaceAll(".", " [dot] "); 
    }
});

// ==========================================================
// ==========================================================
// Abrir las páginas de los proyectos

function ReiniciarProyectosHover() {
    document.getElementById("EnsenarProyectoAiliSSBoton").classList.remove("Proyecto_Actual");
    document.getElementById("EnsenarProyectoMiniBoyBoton").classList.remove("Proyecto_Actual");
    document.getElementById("EnsenarProyectoMaliciousIPsBoton").classList.remove("Proyecto_Actual");
    document.getElementById("EnsenarProyectoChemaHostingBoton").classList.remove("Proyecto_Actual");
}

function EnsenarProyectoAiliSS() {
    document.getElementById("Proyecto-AILI-SS").style.display = "flex";
    document.getElementById("Proyecto-MiniBoy").style.display = "none";
    document.getElementById("Proyecto-Malicious-IPs-And-Domains").style.display = "none";
    document.getElementById("Proyecto-Chema-Hosting").style.display = "none";
    ReiniciarProyectosHover();
    document.getElementById("EnsenarProyectoAiliSSBoton").classList.add("Proyecto_Actual");
}

function EnsenarProyectoMiniBoy() {
    document.getElementById("Proyecto-AILI-SS").style.display = "none";
    document.getElementById("Proyecto-MiniBoy").style.display = "flex";
    document.getElementById("Proyecto-Malicious-IPs-And-Domains").style.display = "none";
    document.getElementById("Proyecto-Chema-Hosting").style.display = "none";
    ReiniciarProyectosHover();
    document.getElementById("EnsenarProyectoMiniBoyBoton").classList.add("Proyecto_Actual");
}

function EnsenarProyectoMaliciousIPs() {
    document.getElementById("Proyecto-AILI-SS").style.display = "none";
    document.getElementById("Proyecto-MiniBoy").style.display = "none";
    document.getElementById("Proyecto-Malicious-IPs-And-Domains").style.display = "flex";
    document.getElementById("Proyecto-Chema-Hosting").style.display = "none";
    ReiniciarProyectosHover();
    document.getElementById("EnsenarProyectoMaliciousIPsBoton").classList.add("Proyecto_Actual");
}

function EnsenarProyectoChemaHosting() {
    document.getElementById("Proyecto-AILI-SS").style.display = "none";
    document.getElementById("Proyecto-MiniBoy").style.display = "none";
    document.getElementById("Proyecto-Malicious-IPs-And-Domains").style.display = "none";
    document.getElementById("Proyecto-Chema-Hosting").style.display = "flex";
    ReiniciarProyectosHover();
    document.getElementById("EnsenarProyectoChemaHostingBoton").classList.add("Proyecto_Actual");
}

// ==========================================================
// ==========================================================
