# ZBlocks / Laboratorio 02

MASM x86, objetos OMF, JWlink, DOSBox. Solo instrucciones de 16 bits; VGA 13h, 320x200. Sin C/C++ ni librerias externas. Codigo de estudio, candidato QA (no compilado aqui con MASM).

## Instalacion y prueba

1. Extrae el ZIP en una carpeta nueva, conserva el laboratorio 01.
2. Copia `Tools/JWlink.exe` de tu laboratorio 01 a `Tools/` de este proyecto. No se redistribuyen binarios de terceros.
3. Visual Studio: File > Open > Folder, selecciona la carpeta que contiene Main.asm.
4. Terminal PowerShell: `powershell -NoProfile -ExecutionPolicy Bypass -File .\Build.ps1 -Run`
5. Si solo deseas ensamblar y enlazar, omite `-Run`. El script localiza ML, genera OBJ/LST y enlaza con JWlink desde Build. Puede recibir -Masm, -Linker o -DosBox con rutas explicitas.

## Teclado
- Inicio: arriba/abajo y Enter. Jugar, Creditos, Musica, Salir. Esc sale.
- Juego: izquierda/derecha, arriba gira, abajo baja un paso. P o Esc abre pausa. M alterna musica en cualquier pantalla.
- Pausa: arriba/abajo y Enter. Reanudar, musica, salir al menu. P/Esc reanuda.
- Game over: regresa al menu aproximadamente 5 segundos despues.

## Reglas
Tablero 5 columnas por 8 filas: 40 bytes, 0 es libre y los otros valores son indices de color. Siete tetrominos, 4 pares de coordenadas por orientacion, origen normalizado. Rotacion rechazada si no cabe (sin wall kicks). La gravedad intenta bajar cada 18 ticks BIOS (~0.99 s). Si no puede, fija la pieza. Una fila llena suma 1 punto y compacta las superiores. Luego se comprueba si alguna columna esta llena o la pieza nueva no puede aparecer. La pausa congela la gravedad; la musica sigue si esta activa. No hay guardado, records ni mouse. La puntuacion WORD se limita naturalmente a 65535 antes de desbordarse; es suficiente para esta practica.

## Modulos
- Main.asm: ciclo no bloqueante, reloj BIOS, teclado, estados.
- Core/Game.asm: datos, colisiones, gravedad, puntuacion, reglas.
- Infrastructure/Video.asm: acceso A000h, pixel, rectangulo.
- Infrastructure/Font.asm: fuente propia 5x7 y cadenas.
- Infrastructure/Audio.asm: PIT y PC Speaker, LA4 SI4 DO5, 36 notas de 10 ticks (~20 s), repeticion.
- Core/Shapes.asm: siete figuras y sus orientaciones.
- Presentation/StartScreen.asm: logo, menu y creditos.
- Presentation/Screen.asm: tablero, pausa y game over.

## QA sugerido
1. Confirmar fondo blanco, cabecera azul, logo, opciones y textos.
2. Cambiar musica en menu, confirmar silencio inmediato y reactivacion.
3. Jugar: esperar caida automatica, mover contra paredes, girar junto a otras piezas, bajar.
4. Pausar durante varios segundos: posicion intacta; reanudar; salir al menu.
5. Completar una fila, verificar +1 y compactacion; verificar derrota por columna o spawn bloqueado.
6. Salir: DOSBox vuelve a texto y altavoz se silencia.

El dibujo se repinta completo cuando cambia el estado; no se ha medido FPS ni se ha probado el binario en DOSBox aqui. Los tiempos y paleta pueden ajustarse en una siguiente revision.
