# Guía del usuario — Símbolos Nacionales

**Símbolos Nacionales** es una aplicación móvil para conocer y estudiar los símbolos y
atributos patrios de Cuba. Organiza el contenido en **6 clases** que se desbloquean de
forma secuencial: debes completar una clase para habilitar la siguiente.

Esta guía es para usuarios finales (no programadores). Si quieres instalar, compilar o
modificar la app, lee [`README.md`](README.md).

## Instalación

### Android (APK)

1. Consigue el archivo `simbolos nacionales.apk` (o compílalo, ver `README.md`).
2. En tu dispositivo Android, habilita "Instalar aplicaciones desconocidas" para el
   gestor de archivos o navegador que uses.
3. Abre el APK y pulsa **Instalar**.
4. Al abrirla por primera vez, la app crea su base de datos local con las 6 clases.

### Linux (escritorio)

```bash
flutter run -d linux
```

## Uso

1. **Pantalla de inicio** — muestra el logo y el botón **COMENZAR**. Pulsa el icono
   ⓘ de la barra superior para ver la información de la app (autor, versión,
   especificaciones) y cambiar el idioma de ese panel entre **EN** y **ES**.
2. **Contenidos** — mapa con las 6 clases. Las clases disponibles se resaltan; las
   bloqueadas aparecen atenuadas.
   - La **clase 1** está disponible desde el inicio.
   - Para entrar a una clase nueva que aún no esté "revisada" debes tocarla **dos veces**
     (confirmación). Las ya desbloqueadas se abren con un toque.
   - El icono 🗑 de la barra superior borra el progreso (pide confirmación).
3. **Clase** — muestra el texto y las imágenes de la clase. Usa las flechas ◀ ▶ de abajo
   para avanzar o retroceder. Al avanzar se desbloquea la clase siguiente.

## Funciones

- Curso lineal de 6 clases sobre los símbolos nacionales.
- Seguimiento de progreso local (qué clases has desbloqueado).
- Reinicio de progreso desde la pantalla de Contenidos.
- Panel de información con cambio de idioma EN/ES.

## Preguntas frecuentes

**¿Se borra mi progreso al actualizar?**
No, mientras conserves la base de datos local (Android: `route.db`). Desinstalar la app
sí elimina el progreso.

**¿Cómo reinicio el curso?**
En **Contenidos**, pulsa el icono 🗑 y confirma.

**¿Por qué no puedo entrar a una clase?**
Primero debes completar/desbloquear la clase anterior.

**La app no abre o se cierra.**
Reinstala la app, reinicia el dispositivo y asegúrate de tener una versión de Android
compatible.

## Soporte

- Autor: Eric Michel Villavicencio Reyes (ElectroZombie)
- GitHub: <https://github.com/ElectroZombie>
- Email: daphniphyllum901@gmail.com

También puedes abrir estos enlaces desde el panel ⓘ de la app.