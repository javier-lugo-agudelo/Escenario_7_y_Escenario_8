Así se califica la Entrega final y sustentación de Integración Continua (200 pts)
Hola, muchachos:

Les comparto cómo se va a calificar la Entrega final (Escenario 7) y la sustentación (Escenario 8), que vencen el martes 8 de diciembre a las 23:55. Como dice el enunciado del proyecto, la plataforma debe quedar totalmente integrada con contenedores, Jenkins y servicios de integración continua en la nube, con el historial de cambios, las sugerencias para la solución de problemas, las responsabilidades y las opiniones consolidadas en un documento.

Un ajuste importante: Por eso se piden DOS servicios de CI en la nube además de Jenkins: Travis CI si tienen acceso, o una alternativa gratuita equivalente (GitHub Actions, GitLab CI/CD o CircleCI), y un segundo servicio distinto del primero en lugar de Codeship.

Son 200 puntos:

1. Plataforma integrada: contenedores y Jenkins (25 pts): los dos contenedores de la Entrega 1 funcionando y el pipeline de Jenkins de la Entrega 2 (Jenkinsfile) construyéndolos y probándolos con disparo automático, con las mejoras sugeridas en la retroalimentación.
2. Primer servicio de CI en la nube, Travis CI o equivalente (25 pts): construye y prueba en cada push o pull request, con historial y un build fallido y su corrección.
3. Segundo servicio de CI en la nube, en lugar de Codeship (20 pts): el mismo flujo en otro servicio; si además publica la imagen (Docker Hub o GitHub Container Registry) o despliega, queda en Excelente.
4. Comparación de las herramientas (15 pts): Jenkins frente a los dos servicios en la nube, con datos propios (tiempos medidos, costos, configuración) y cuál recomiendan para su proyecto.
5. Historial de cambios (20 pts): CHANGELOG con versiones etiquetadas en GitHub (versionado semántico), coherente con los commits de las tres entregas.
6. Sugerencias para la solución de problemas (20 pts): al menos 5 problemas que les pasaron de verdad, con causa, solución, prevención y evidencia.
7. Responsabilidades y opiniones (15 pts): el rol de cada integrante, verificable en los commits, y la opinión de cada uno sobre las herramientas.
8. Documento final consolidado (20 pts): portada con integrantes, enlaces al repositorio y a los servicios de CI, diagrama del flujo completo, capturas propias, conclusiones y referencias en APA.
9. Sustentación en video de máximo 5 minutos (40 pts): un cambio en el código dispara Jenkins y los servicios en la nube y se ven el build, las pruebas y el resultado; cada integrante aparece explicando su parte. El enlace del video va en el documento (YouTube no listado u OneDrive con acceso para el docente).

Cada criterio se califica en cuatro niveles: Excelente (100 %), Bueno (75 %), Básico (50 %) e Insuficiente (25 % o menos).

Un consejo: vayan guardando capturas y anotando los errores que les aparezcan mientras trabajan; con eso arman los puntos 5 y 6 sin esfuerzo extra.

Las dos entregas anteriores estan en C:\Users\sneaky\Desktop\Proyecto_1_Escenario_3 y C:\Users\sneaky\Desktop\Proyecto_2_Semana_5