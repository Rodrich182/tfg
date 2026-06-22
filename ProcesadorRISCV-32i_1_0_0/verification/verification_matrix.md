# Matriz de verificacion RV32I

## Convencion de nombres
- `tb_unit_*_selfcheck.vhd`: testbench autocheck de un modulo VHDL aislado.
- `tb_bd_*_wave.vhd`: testbench de observacion de formas de onda para un block design.
- `tb_sys_*_wave.vhd`: testbench de sistema completo orientado a waveforms.
- `tb_sys_*_selfcheck.vhd`: testbench de sistema completo con comprobacion automatica.
- `tb_rv32i_vectors_pkg.vhd`: paquete compartido de vectores esperados e instrucciones de prueba.

## Programas firmware asociados
- `firmware/programs/rv32i_instruction_selfcheck.S`
  Recorrido autocheck de instrucciones RV32I implementadas, con checkpoints en LEDs.
- `firmware/programs/tfg_mmio_minimo.c`
  Validacion del flujo `.c -> .coe` y del acceso MMIO a LEDs y botones sin secciones `.data` ni `.rodata`.
- `firmware/programs/fpga_four_stage_buttons_demo.c`
  Demo funcional por botones ya existente, reutilizada para pruebas de sistema.

## Testbenches previstos

| Ambito | Bloque / diseno | Testbench propuesto | Tipo | Datos esperados |
| --- | --- | --- | --- | --- |
| Unidad | `ALU` | `tb_unit_alu_selfcheck.vhd` | autocheck | `tb_rv32i_vectors_pkg.vhd` |
| Unidad | `ALU_decod` | `tb_unit_alu_decoder_selfcheck.vhd` | autocheck | `tb_rv32i_vectors_pkg.vhd` |
| Unidad | `Main_Control` | `tb_unit_main_control_selfcheck.vhd` | autocheck | `tb_rv32i_vectors_pkg.vhd` |
| Unidad | `sign_extend_Order` | `tb_unit_sign_extend_selfcheck.vhd` | autocheck | `tb_rv32i_vectors_pkg.vhd` |
| Unidad | `Banco_Registros` | `tb_unit_register_bank_selfcheck.vhd` | autocheck | constantes locales |
| Unidad | `PC_resume` | `tb_unit_pc_resume_selfcheck.vhd` | autocheck | constantes locales |
| Unidad | `Data_memory_bd` | `tb_unit_data_memory_bd_selfcheck.vhd` | autocheck | constantes locales |
| Unidad | `GPIO_Peripheral` | `tb_unit_gpio_peripheral_selfcheck.vhd` | autocheck | constantes locales |
| Unidad | `MMIO_Address_Decoder` | `tb_unit_mmio_address_decoder_selfcheck.vhd` | autocheck | constantes locales |
| Unidad | `UPG_Memory_Interface` | `tb_unit_upg_memory_interface_selfcheck.vhd` | autocheck | constantes locales |
| Block design | `UC_2_0_0` | `tb_bd_uc_2_0_0_wave.vhd` | waveforms | ROM activa del diseno |
| Sistema | `cpu_2_0_0_wrapper` | `tb_sys_cpu_2_0_0_wrapper_wave.vhd` | waveforms | `fpga_four_stage_buttons_demo.coe` |
| Sistema | `cpu_2_0_0_wrapper` | `tb_sys_cpu_2_0_0_wrapper_buttons_demo_selfcheck.vhd` | autocheck | `fpga_four_stage_buttons_demo.coe` |
| Sistema | `cpu_2_0_0_wrapper` | `tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.vhd` | autocheck | `rv32i_instruction_selfcheck.coe` |
| Sistema | `cpu_2_0_0_wrapper` | `tb_sys_cpu_2_0_0_wrapper_tfg_mmio_selfcheck.vhd` | autocheck | `tfg_mmio_minimo.coe` |

## Criterio de cobertura
- Los bloques puramente combinacionales se verifican con arrays de vectores esperados.
- Los bloques secuenciales se verifican con secuencias de reloj y aserciones sobre estado observable.
- El camino de datos completo se valida dos veces:
  - con la demo de botones, para un caso funcional cercano a placa.
  - con el programa `rv32i_instruction_selfcheck`, para cubrir instrucciones implementadas de RV32I sin depender de `ecall`/`resume`.
- No se crea un testbench dedicado para `Resume_Pulse_Sync` ni para la mecanica de `halt/resume`, por decision explicita del proyecto.

## Uso recomendado en la memoria
- Apendice A: tabla anterior, para localizacion rapida de pruebas.
- Apendice B: resultados resumidos de cada `tb_unit_*_selfcheck`.
- Apendice C: capturas de waveform de `tb_bd_uc_2_0_0_wave` y `tb_sys_cpu_2_0_0_wrapper_wave`.
- Apendice D: evidencia del flujo firmware (`.c/.S -> .coe`) con `tfg_mmio_minimo`, `fpga_four_stage_buttons_demo` y `rv32i_instruction_selfcheck`.
