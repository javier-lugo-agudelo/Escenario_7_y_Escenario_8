# Guion de Video — Escenario 8 (Sustentación)
## Sistema de Inventarios CI/CD — Duración máxima: 5 minutos

---

## Preparación previa al video (NO grabar esto)

Antes de comenzar a grabar, asegurarse de tener listo:

- [ ] Jenkins corriendo en http://localhost:8080 (haber hecho un build previo exitoso)
- [ ] Terminal abierta en la raíz del proyecto
- [ ] Repositorio GitHub abierto en el navegador (pestaña Actions)
- [ ] CircleCI abierto en el navegador (pestaña Pipelines)
- [ ] Docker Hub abierto en el navegador (pestaña repositorio `inventario-app`)
- [ ] Editor de código abierto con `app/app.py`
- [ ] Resolución de pantalla: 1920x1080, fuente de terminal grande (16pt mínimo)
- [ ] Microfono probado, sin ruido de fondo

---

## SEGMENTO 1: Introducción (0:00 — 0:30)

**Pantalla:** Slide o documento con nombre del proyecto y equipo

**Locutor (cualquier integrante):**

> "Hola, somos el equipo [NOMBRES]. Este es nuestro proyecto final de Integración Continua: un sistema de inventarios construido con Flask y PostgreSQL, con tres servicios de CI funcionando en paralelo.
>
> En los próximos cinco minutos vamos a demostrar que un único cambio en el código fuente dispara automáticamente Jenkins en local, GitHub Actions y CircleCI en la nube, y que CircleCI publica la imagen resultante en Docker Hub.
>
> Comenzamos."

---

## SEGMENTO 2: Contenedores + Jenkins en ejecución (0:30 — 1:30)

**Pantalla:** Cambiar a la terminal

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

**Acción:** Cambiar al navegador, mostrar Jenkins en http://localhost:8080

**Locutor:**

> "Aquí vemos el dashboard de Jenkins. El job `inventario-pipeline` tiene el último build en verde. Entramos al Stage View para ver los cuatro stages del último build exitoso."

**Acción:** Hacer clic en el job, mostrar el Stage View con Checkout, Lint, Build y Test en verde.

**Locutor:**

> "Checkout, Lint, Build y Test — todos exitosos. El tiempo total fue de aproximadamente dos minutos cuarenta y cinco segundos. Noten el stage Lint con flake8, que añadimos en esta entrega para detectar errores de estilo antes de construir la imagen."

---

## SEGMENTO 3: Hacer un cambio de código y push (1:30 — 2:30)

**Pantalla:** Editor de código con `app/app.py`

**Locutor:**

> "Ahora vamos a hacer un cambio real en el código para demostrar el disparo automático de los tres pipelines."

**Acción:** Abrir `app/app.py`, ir al final de la función `health()`, cambiar la respuesta:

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

> "Añadimos el campo `version` al endpoint de health check. Este es un cambio menor pero real — exactamente el tipo de cambio que un equipo haría en producción."

**Acción:** Guardar el archivo, ir a la terminal y ejecutar:
```bash
git add app/app.py
git commit -m "feat: añadir campo version al health endpoint"
git push origin main
```

**Locutor:**

> "Guardamos, commit y push. Ahora observamos cómo los tres servicios reaccionan."

---

## SEGMENTO 4: Jenkins auto-trigger + GitHub Actions (2:30 — 3:30)

**Pantalla:** Dividida o alternando entre Jenkins y GitHub Actions

**Locutor:**

> "En Jenkins, el trigger `pollSCM` detectará el cambio en los próximos cinco minutos. Para la demo, podemos dispararlo manualmente haciendo clic en 'Build Now'."

**Acción:** Hacer clic en "Build Now" en Jenkins, ver cómo aparece el nuevo build en la lista.

**Locutor:**

> "El pipeline está corriendo. Mientras Jenkins ejecuta en local, cambiamos a GitHub Actions."

**Acción:** Cambiar al navegador con GitHub Actions abierto.

**Locutor:**

> "GitHub Actions ya detectó el push. Vemos el workflow `CI - GitHub Actions` disparado hace segundos. El primer job, 'Pruebas unitarias', ya está en curso."

**Acción:** Hacer clic en el workflow en ejecución, mostrar los logs del job `test`.

**Locutor:**

> "Aquí vemos los cinco tests unitarios ejecutándose: health check, guardar mensaje exitoso, mensaje sin contenido, mensaje vacío y listar mensajes. Todos pasan sin conexión a base de datos real, usando mocking."

**Acción:** Esperar que `test` termine (verde) y que `build-and-integration` inicie.

**Locutor:**

> "El primer job terminó en verde. El segundo job, Build + Integración, está comenzando. Este levanta el stack completo con Docker Compose y hace pruebas de integración reales."

---

## SEGMENTO 5: CircleCI + Docker Hub (3:30 — 4:30)

**Pantalla:** CircleCI dashboard

**Locutor:**

> "Cambiamos a CircleCI, que también detectó el push."

**Acción:** Mostrar el pipeline de CircleCI con los dos jobs (`test` y `build-and-push`).

**Locutor:**

> "CircleCI ejecuta primero el job `test` en paralelo con GitHub Actions — ambos usando los mismos cinco tests unitarios. Una vez que `test` pasa, se lanza `build-and-push`, que corre en una máquina virtual Ubuntu completa."

**Acción:** Hacer clic en el job `build-and-push`, mostrar los steps en ejecución o ya completados.

**Locutor:**

> "Este job construye la imagen Docker, levanta el stack, verifica el health check, hace el test de integración, y finalmente publica la imagen en Docker Hub con dos tags: el SHA del commit y el tag `latest`."

**Acción:** Cambiar al navegador con Docker Hub abierto.

**Locutor:**

> "Aquí en Docker Hub vemos el repositorio `usuario/inventario-app`. El tag `latest` fue actualizado hace momentos por CircleCI. Este es el criterio de calificación 'Excelente': la imagen está disponible públicamente para cualquier equipo que quiera desplegarla."

**Acción:** Mostrar los tags del repositorio en Docker Hub, señalar `latest` y el tag con el SHA del commit.

---

## SEGMENTO 6: Los tres servicios en verde — Conclusión (4:30 — 5:00)

**Pantalla:** Tres ventanas de navegador lado a lado (Jenkins, GitHub Actions, CircleCI)

**Locutor:**

> "Para cerrar, mostramos los tres servicios simultáneamente en verde."

**Acción:** Mostrar Jenkins Stage View con build exitoso, GitHub Actions con ambos jobs en verde, CircleCI con ambos jobs en verde.

**Locutor:**

> "Un único commit en GitHub disparó tres pipelines de CI independientes. Jenkins verificó el código en local. GitHub Actions validó la imagen en la nube. CircleCI publicó la imagen en Docker Hub. Esto es integración continua funcionando de extremo a extremo.
>
> Gracias por ver nuestra presentación. El código fuente, el CHANGELOG completo y la documentación están en el repositorio de GitHub del equipo."

---

## Notas de edición

- **Cortes:** Usar cortes directos, no transiciones animadas.
- **Velocidad:** Si alguna parte del pipeline tarda (CircleCI puede tardar ~3 min), acelerar el video x2 o x4 durante la espera, avisando con texto en pantalla: "⏩ Acelerado x3 — esperando build".
- **Subtítulos:** Añadir subtítulos con los nombres de los integrantes cuando hablan (nombre debajo en la pantalla).
- **Duración:** Si el video supera 5 minutos, recortar el Segmento 4 — mostrar solo el inicio y el final de GitHub Actions, no los logs completos.
- **Audio:** Revisar que no haya sonidos de notificaciones del sistema durante la grabación.

---

## Checklist final antes de subir el video

- [ ] El video dura 5 minutos o menos
- [ ] Se ven claramente los tres servicios de CI en verde
- [ ] Se ve Docker Hub con la imagen publicada
- [ ] Se mencionan los nombres de todos los integrantes
- [ ] El audio es claro y sin ruidos de fondo
- [ ] La resolución es suficiente para leer el texto en pantalla
