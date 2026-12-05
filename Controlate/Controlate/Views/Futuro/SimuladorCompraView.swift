//
//  SimuladorCompraView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftUI
import SwiftData

// "¿Puedo comprarlo?": va dentro de una sección de List o Form
struct SimuladorCompraView: View {
    let resumen: ResumenFinanciero

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    @State private var textoPrecio: String
    @State private var meses: Int

    init(resumen: ResumenFinanciero, precioInicial: String = "", mesesIniciales: Int = 1) {
        self.resumen = resumen
        _textoPrecio = State(initialValue: precioInicial)
        _meses = State(initialValue: mesesIniciales)
    }

    private var simulacion: Simulacion? {
        guard let precio = Decimal(textoDeMonto: textoPrecio), precio > 0 else { return nil }
        return resumen.simular(compra: precio, meses: meses)
    }

    var body: some View {
        CampoMonto(titulo: "Precio", texto: $textoPrecio, obligatorio: false)

        Picker("Cómo lo pagas", selection: $meses) {
            Text("De contado").tag(1)
            Text("3 meses sin intereses").tag(3)
            Text("6 meses sin intereses").tag(6)
            Text("12 meses sin intereses").tag(12)
        }

        Group {
            if let simulacion {
                VStack(alignment: .leading, spacing: Tema.Espacio.s) {
                    Text("Te quedarían por día")
                        .font(.subheadline)
                        .foregroundStyle(Tema.Paleta.tintaSuave)
                    Text(simulacion.disponiblePorDia.enMoneda())
                        .font(.title.monospacedDigit())
                        .foregroundStyle(Tema.Paleta.tinta)
                        .contentTransition(reducirMovimiento ? .opacity : .numericText())
                    EtiquetaEstado(estado: simulacion.estado)
                    if meses > 1 {
                        Text("Pagarías \(simulacion.mensualidad.enMoneda()) al mes durante \(meses) meses")
                            .font(.subheadline)
                            .foregroundStyle(Tema.Paleta.tintaSuave)
                    }
                }
                .accessibilityElement(children: .combine)
                .transition(.opacity)
            } else {
                Text("Escribe un precio para ver cómo te afectaría.")
                    .foregroundStyle(Tema.Paleta.tintaSuave)
                    .transition(.opacity)
            }
        }
        .animation(.default, value: simulacion?.disponiblePorDia)
    }
}

#Preview("Compra a 6 meses") {
    let contenedor = DatosDeEjemplo.contenedor

    List {
        Section("¿Puedo comprarlo?") {
            SimuladorCompraView(resumen: .deEjemplo(contenedor), precioInicial: "3000", mesesIniciales: 6)
        }
    }
    .modelContainer(contenedor)
}

#Preview("Vacío y oscuro") {
    let contenedor = DatosDeEjemplo.contenedor

    List {
        Section("¿Puedo comprarlo?") {
            SimuladorCompraView(resumen: .deEjemplo(contenedor))
        }
    }
    .modelContainer(contenedor)
    .preferredColorScheme(.dark)
}
