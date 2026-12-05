//
//  ResumenOnboardingView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct ResumenOnboardingView: View {
    let configuracion: ConfiguracionInicial
    let pasosCompletos: Int

    @Environment(\.dismiss) private var cerrar

    private var tieneCuenta: Bool {
        pasosCompletos >= 1 && !configuracion.nombreCuenta.isEmpty
    }

    private var tieneCargos: Bool {
        pasosCompletos >= 3 && !configuracion.cargos.isEmpty
    }

    private var tieneColchon: Bool {
        pasosCompletos >= 4 && configuracion.mesesColchon > 0
    }

    private var listo: [String] {
        var lista: [String] = []
        if tieneCuenta {
            lista.append("\(configuracion.nombreCuenta) con \(configuracion.saldoActual.enMonedaConSigno)")
        }
        if pasosCompletos >= 2 {
            let frecuencia = configuracion.frecuenciaIngreso.nombre.lowercased()
            if let monto = configuracion.montoIngreso, monto > 0 {
                lista.append("Ingreso \(frecuencia) de \(monto.enMoneda())")
            } else {
                lista.append("Ingreso \(frecuencia)")
            }
        }
        if tieneCargos {
            let cantidad = configuracion.cargos.count
            lista.append(cantidad == 1 ? "1 cargo fijo o suscripción" : "\(cantidad) cargos fijos y suscripciones")
        }
        if tieneColchon {
            let meses = configuracion.mesesColchon
            lista.append(meses == 1 ? "Colchón de 1 mes de gastos" : "Colchón de \(meses) meses de gastos")
        }
        return lista
    }

    private var pendiente: [String] {
        var lista: [String] = []
        if !tieneCuenta { lista.append("Tu primera cuenta, en Inicio") }
        if pasosCompletos < 2 { lista.append("Tu ingreso y cada cuánto te pagan") }
        if !tieneCargos { lista.append("Tus cargos fijos y suscripciones, en Suscripciones") }
        if !tieneColchon { lista.append("Tu colchón, en Metas") }
        return lista
    }

    var body: some View {
        NavigationStack {
            List {
                if !listo.isEmpty {
                    Section("Listo") {
                        ForEach(listo, id: \.self) { texto in
                            Label(texto, systemImage: "checkmark")
                        }
                    }
                    .filaDeLista()
                }
                if !pendiente.isEmpty {
                    Section("Puedes completarlo después") {
                        ForEach(pendiente, id: \.self) { texto in
                            Label(texto, systemImage: "clock")
                        }
                    }
                    .filaDeLista()
                }
            }
            .fondoDePantalla()
            .navigationTitle("Todo listo")
            .safeAreaInset(edge: .bottom) {
                Button("Empezar") { cerrar() }
                    .buttonStyle(.principal)
                    .padding(Tema.Espacio.l)
                    .background(Tema.Paleta.fondo)
            }
        }
    }
}

#Preview("Completo") {
    var configuracion = ConfiguracionInicial()
    configuracion.nombreCuenta = "Débito"
    configuracion.saldoActual = 3500
    configuracion.montoIngreso = 9000
    configuracion.cargos = [
        CargoInicial(nombre: "Renta", monto: 5200, frecuencia: .mensual, proximoCobro: .now, esCargoFijo: true)
    ]

    return ResumenOnboardingView(configuracion: configuracion, pasosCompletos: 4)
}

#Preview("Saltó en el paso 2") {
    var configuracion = ConfiguracionInicial()
    configuracion.nombreCuenta = "Efectivo"

    return ResumenOnboardingView(configuracion: configuracion, pasosCompletos: 1)
}
