# Cambios

## 0.1.0 (2027-01-01)

Primera versión, para Companion Command 0.22.1, Bandits 2 y el juego 42.23. Probada solo fuera del juego.

### Pantalla partida y mando

- Cada jugador tiene su cuadrilla, su elegido, sus órdenes, sus contratos, sus puntos y sus marcas en el mapa. En el original todo es del jugador 1.
- Ventana nueva, una por jugador, dentro de su parte de la pantalla (entra en 640x720 con la letra normal). Se maneja entera con mando o con mouse. Tiene las ocho solapas del original.
- Rueda de órdenes dentro de la de gestos: reclutar, quedarse, seguir, todos, elegir, dejar de guardia, pasar cosas. Con teclado, también con F9.
- Apodo con el teclado en pantalla del juego, angostado para entrar en media pantalla.
- El botón CC aparece solo para quien juega con mouse, dentro de su parte.
- La base y el dinero del mercado son de la partida y se comparten. Se puede apagar en las opciones.
- El comercio funciona entre los de la misma pantalla, de mano en mano.
- Los reclutas no ocupan el último asiento si otro jugador está al lado del auto.

### Arreglos

- Al volver a una zona, el recluta quedaba atado a un cuerpo que ya no existía y no obedecía más. También volvía sin su filtro de búsqueda ni su formación.
- Con "cuerpo a cuerpo", las armas de fuego se perdían al alejarse.
- Una amenaza en otro piso ya no dispara un rescate permanente, y quien tiene orden de quedarse no cruza el mapa.
- "Quedarse" lo clavaba donde estuviera parado. Ahora defiende su lugar y vuelve a él.
- Cambiar de oficio le borraba lo que estaba haciendo, y reclutar en una partida local podía borrarle la cuadrilla.
- Un recluta muerto sale de la lista. Si muere tu personaje, los suyos se quedan en el lugar y el siguiente puede volver a reclutarlos con lo que sabían.
- Despedir a alguien lo libera de verdad.
- Los contratos aceptados no desaparecen al alejarse de los reclutas, se pueden abandonar, y entregan lo que llevás en la mochila.
- El contacto de una escolta queda libre al terminar. Si muere, el contrato se cierra.
- Las bajas de los veteranos se cuentan: antes nadie pasaba de novato.
- El mercado usa lo que llevás en la mochila, no vende favoritos ni lo que tenés en la mano, y avisa si la compra quedó en el piso. Se corrigieron los objetos que no existen en esta versión del juego.
- Dar algo que tenías en la mano o puesto ya no te lo deja también a vos.
- El filtro de pánico no andaba: un recluta al lado ya no asusta, un zombi sí.
- Una tabla con clip o una guitarra ya no cuentan como munición.
- Mensajes que estaban en alemán, ahora en tu idioma.

### Rendimiento

- Un solo reloj para todo, y cada tarea corre cuando hace falta. El original recorría la lista entera de zombis unas 34 veces por segundo; ahora usa el índice que ya mantiene Bandits.
- Con seis reclutas y 250 zombis cerca, lo que el mod hace por cuadro baja de unas 2250 llamadas al motor a unas 63, y de 2,2 a 0,3 ms en la máquina de prueba.
- El registro de diagnóstico viene apagado.
