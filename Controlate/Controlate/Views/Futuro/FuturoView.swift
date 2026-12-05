//
//  FuturoView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct FuturoView: View {
    @Query private var cuentas: [Cuenta]
    @Query private var suscripciones: [Suscripcion]
    @Query private var movimientos: [Movimiento]
    @Query private var metas: [Meta]
    @Query private var perfiles: [Perfil]

    private var resumen: ResumenFinanciero {
        ResumenFinanciero(
            cuentas: cuentas,
            suscripciones: suscripciones,
            movimientos: movimientos,
            metas: metas,
            perfil: perfiles.first
        )
    }

    var body: some View {
        let resumen = self.resumen

        NavigationStack {
            List {
                Section {
                    SimuladorCompraView(resumen: resumen)
                } header: {
                    Text("¿Puedo comprarlo?")
                } footer: {
                    Text("A meses sin intereses solo cuenta la primera mensualidad.")
                }
                .filaDeLista()

                Section {
                    if resumen.cobrosPendientes.isEmpty {
                        Text("No tienes cobros en estos días.")
                            .foregroundStyle(Tema.Paleta.tintaSuave)
                    }
                    ForEach(resumen.cobrosPendientes) { cobro in
                        FilaConMonto(
                            titulo: cobro.nombre,
                            detalle: cobro.fecha.diaYMes,
                            monto: cobro.monto.enMoneda()
                        )
                    }
                    FilaConMonto(
                        titulo: "Saldo estimado",
                        detalle: "Al \(resumen.fechaLimite.diaYMes), en efectivo y débito",
                        monto: resumen.disponible.enMonedaConSigno,
                        enPeligro: resumen.disponible < 0
                    )
                } header: {
                    Text("Antes de tu próximo ingreso")
                }
                .filaDeLista()
            }
            .fondoDePantalla()
            .navigationTitle("Futuro")
            .subtitulo("¿Qué viene?")
        }
    }
}

#Preview("Vacío") {
    FuturoView()
        .modelContainer(for: [Suscripcion.self, Cuenta.self, Movimiento.self, Categoria.self, Meta.self, Perfil.self], inMemory: true)
}

#Preview("Con datos") {
    FuturoView()
        .modelContainer(DatosDeEjemplo.contenedor)
}

#Preview("Horizontal", traits: .landscapeLeft) {
    FuturoView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
