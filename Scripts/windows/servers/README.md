# Scripts para Windows Server

## Scripts

### `plan_alto_rendimiento.bat`

Activa el plan de Alto rendimiento y configura el boton fisico para apagar en todos los planes existentes. No cambia la suspension ni la opcion de apagado de la pantalla de inicio de sesion.

### `apagar_con_boton.bat`

Configura el boton fisico para apagar en todos los planes y permite mostrar la opcion **Apagar** en la pantalla de inicio de sesion (`shutdownwithoutlogon=1`). No cambia el plan de energia. Una persona puede usar esa opcion desde la pantalla de inicio sin iniciar sesion; la configuracion del registro requiere ejecutar el BAT como administrador.

Ejecuta cada archivo **como administrador**. Ambos usan herramientas de CMD (`powercfg`, `reg` y `findstr`), sin invocar PowerShell. Verifican que Windows haya guardado los ajustes y devuelven un error si no se aplican.

Una pulsacion del boton fisico solicita un apagado ordenado a Windows; no corta la energia instantaneamente y el apagado puede tardar mientras Windows cierra servicios. La verificacion confirma que Windows guardo los ajustes, pero no prueba el interruptor, el firmware, la placa base ni que el sistema operativo responda. Mantener pulsado el boton suele forzar el corte de energia y puede causar perdida o corrupcion de datos. Para emergencias reales, conserva un metodo independiente de administracion (BMC como iDRAC/iLO/IPMI o UPS administrable) y prueba el boton en una ventana de mantenimiento. Las directivas de dominio o utilidades del fabricante pueden sobrescribir estos valores o interceptar la pulsacion.
