# Guion de Video — Escenario 8 (Sustentación)
## Sistema de Inventarios CI/CD — Duración máxima: 5 minutos

---

## Preparación previa al video (NO grabar esto)

Antes de comenzar a grabar, asegurarse de tener listo:

- [ ] Jenkins corriendo en http://localhost:8080 (haber hecho un build previo exitoso)
- [ ] Terminal abierta en la raíz del proyecto
- [ ] Repositorio GitHub abierto en el navegador (pestaña Actions)
- [ ] GitLab CI/CD abierto en el navegador (pestaña Pipelines)
- [ ] Docker Hub abierto en el navegador (repositorio `javierlugoagudelo/inventario-app`)
- [ ] Editor de código abierto con `app/app.py`
- [ ] Resolución de pantalla: 1920x1080, fuente de terminal grande (16pt mínimo)
- [ ] Micrófono probado, sin ruido de fondo

---

## SEGMENTO 1: Introducción (0:00 — 0:30)

**Pantalla:** Slide o documento con nombre del proyecto e integrante

**Locutor:**

> "Hola, soy Javier Lugo Agudelo. Este es mi proyecto final de Integración Continua: un sistema de inventarios construido con Flask y PostgreSQL, con tres servicios de CI funcionando en paralelo.
>
> En los próximos cinco minutos voy a demostrar que un único cambio en el código fuente dispara automáticamente Jenkins en local, GitHub Actions y GitLab CI/CD en la nube, y que GitLab publica la imagen resultante en Docker Hub.
>
> Comenzamos."

---

## SEGMENTO 2: Contenedores + Jenkins en ejecución (0:30 — 1:30)

**Pantalla:** Terminal

**Locutor:**

> "Primero, mostramos el estado actual de los contenedores."

**Acción:** Ejecutar en terminal:
```bash
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

**Lo que debe verse:**
```
NAMES              STATUS              PORTS
jenkins_server     Up 2 hours          0.0.0.0:8080->8080/tcp
```

**Locutor:**

> "Jenkins está corriendo. Vamos a la interfaz web."

**Acción:** Cambiar al navegador → Jenkins en http://localhost:8080

**Locutor:**

> "Aquí vemos el dashboard de Jenkins. El job `inventario-pipeline` tiene el último build en verde. Entramos al Stage View para ver los cuatro stages."

**Acción:** Clic en el job → mostrar Stage View con Checkout, Lint, Build y Test en verde.

**Locutor:**

> "Checkout, Lint, Build y Test — todos exitosos. El tiempo total fue de aproximadamente dos minutos cuarenta y cinco segundos. El stage Lint con flake8 detecta errores de estilo antes de construir la imagen."

---

## SEGMENTO 3: Hacer un cambio de código y push (1:30 — 2:30)

**Pantalla:** Editor de código con `app/app.py`

**Locutor:**

> "Ahora voy a hacer un cambio real en el código para demostrar el disparo automático de los tres pipelines."

**Acción:** Abrir `app/app.py`, modificar la función `health()`:

```python
# Antes
@app.route("/health")
def health():
    return {"status": "ok", "servicio": "inventario-app"}

# Después — añadir campo version
@app.route("/health")
def health():
    return {"status": "ok", "servicio": "inventario-app", "version": "1.2.0"}
```

**Locutor:**

> "Añado el campo `version` al endpoint de health check. Este es un cambio menor pero real."

**Acción:** Guardar el archivo → terminal:
```bash
git add app/app.py
git commit -m "feat: añadir campo version al health endpoint"
git push origin main
```

**Locutor:**

> "Guardado, commit y push. Ahora observamos cómo los tres servicios reaccionan."

---

## SEGMENTO 4: Jenkins auto-trigger + GitHub Actions (2:30 — 3:30)

**Pantalla:** Alternando entre Jenkins y GitHub Actions

**Locutor:**

> "En Jenkins, el trigger `pollSCM` detectará el cambio en los próximos cinco minutos. Para la demo, lo disparo manualmente con 'Build Now'."

**Acción:** Clic en "Build Now" en Jenkins → ver el nuevo build en la lista.

**Locutor:**

> "El pipeline está corriendo. Mientras Jenkins ejecuta en local, cambio a GitHub Actions."

**Acción:** Cambiar al navegador con GitHub Actions.

**Locutor:**

> "GitHub Actions ya detectó el push. Vemos el workflow `CI - GitHub Actions` disparado hace segundos. El primer job, 'Pruebas unitarias', ya está en curso."

**Acción:** Clic en el workflow → mostrar logs del job `test`.

**Locutor:**

> "Aquí vemos los cinco tests unitarios: health check, guardar mensaje exitoso, mensaje sin contenido, contenido vacío y listar mensajes. Todos usan mocking — sin base de datos real."

**Acción:** Esperar que `test` termine (verde) y que `build-and-integration` inicie.

**Locutor:**

> "Primer job en verde. El segundo job, Build + Integración, levanta el stack completo con Docker Compose y hace pruebas de integración reales contra la base de datos."

---

## SEGMENTO 5: GitLab CI/CD + Docker Hub (3:30 — 4:30)

**Pantalla:** GitLab CI/CD — https://gitlab.com/edu-group2731350/Escenario_7_y_Escenario_8/-/pipelines

**Locutor:**

> "Cambio a GitLab CI/CD, que también detectó el push via mirror automático desde GitHub."

**Acción:** Mostrar el pipeline de GitLab con los tres stages (`test`, `build`, `deploy`).

**Locutor:**

> "GitLab ejecuta tres stages en secuencia. Primero `test` con los mismos cinco tests unitarios. Luego `build`, que levanta el stack con Docker Compose y hace las pruebas de integración con Docker-in-Docker. Y finalmente `deploy`, que solo se ejecuta en la rama `main`."

**Acción:** Clic en el stage `deploy` → mostrar los steps en ejecución o ya completados.

**Locutor:**

> "El stage `deploy` construye la imagen con el SHA del commit, la etiqueta como `latest`, hace login en Docker Hub y publica ambos tags. Vamos a Docker Hub para verificar."

**Acción:** Cambiar al navegador con Docker Hub abierto → `javierlugoagudelo/inventario-app`.

**Locutor:**

> "Aquí en Docker Hub vemos el repositorio `javierlugoagudelo/inventario-app`. El tag `latest` fue actualizado por GitLab CI/CD. Este es el criterio de calificación 'Excelente': la imagen está disponible públicamente para cualquier equipo que quiera desplegarla."

**Acción:** Mostrar los tags del repositorio → señalar `latest` y el tag con el SHA del commit.

---

## SEGMENTO 6: Los tres servicios en verde — Conclusión (4:30 — 5:00)

**Pantalla:** Tres ventanas lado a lado (Jenkins, GitHub Actions, GitLab CI/CD)

**Locutor:**

> "Para cerrar, muestro los tres servicios simultáneamente en verde."

**Acción:** Mostrar Jenkins Stage View con build exitoso, GitHub Actions con ambos jobs en verde, GitLab CI/CD con los tres stages en verde.

**Locutor:**

> "Un único commit en GitHub disparó tres pipelines de CI independientes. Jenkins verificó el código en local. GitHub Actions validó la imagen en la nube. GitLab CI/CD publicó la imagen en Docker Hub. Esto es integración continua funcionando de extremo a extremo.
>
> El código fuente, el CHANGELOG y la documentación completa están en el repositorio de GitHub. Gracias."

---

## Notas de edición

- **Cortes:** Usar cortes directos, sin transiciones animadas.
- **Velocidad:** Si alguna parte del pipeline tarda (GitLab puede tardar ~3-4 min por el DinD), acelerar el video x2 o x4 durante la espera con texto en pantalla: "⏩ Acelerado x3 — esperando build".
- **Subtítulos:** Añadir el nombre `Javier Lugo Agudelo` debajo en pantalla cuando habla.
- **Duración:** Si el video supera 5 minutos, recortar el Segmento 4 — mostrar solo el inicio y el final de GitHub Actions, no los logs completos.
- **Audio:** Revisar que no haya sonidos de notificaciones del sistema durante la grabación.

---

## Checklist final antes de subir el video

- [ ] El video dura 5 minutos o menos
- [ ] Se ven claramente los tres servicios de CI en verde (Jenkins, GitHub Actions, GitLab CI/CD)
- [ ] Se ve Docker Hub con la imagen `javierlugoagudelo/inventario-app:latest` publicada
- [ ] Aparece Javier Lugo Agudelo explicando su parte
- [ ] El audio es claro y sin ruidos de fondo
- [ ] La resolución es suficiente para leer el texto en pantalla
- [ ] El enlace del video (YouTube no listado u OneDrive) está en el documento final
