//
//  DesgloseView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftUI
import SwiftData

struct DesgloseView: View {
    let resumen: ResumenFinanciero

    @Environment(\.dismiss) private var cerrar

    var body: some View {
        NavigationStack {
            List {
                Section {
                    FilaConMonto(
                        titulo: "Dinero para gastar",
                        detalle: "Efectivo y débito",
                        monto: resumen.dineroActual.enMonedaConSigno,
                        enPeligro: resumen.dineroActual < 0
                    )
                } footer: {
                    Text("El ahorro y las tarjetas de crédito no cuentan como dinero para gastar.")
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
                            monto: (-cobro.monto).enMonedaConSigno
                        )
                    }
                } header: {
                    Text("Menos lo que se cobra antes del \(resumen.fechaLimite.diaYMes)")
                }
                .filaDeLista()

                Section {
                    FilaConMonto(
                        titulo: "Te queda",
                        monto: resumen.disponible.enMonedaConSigno,
                        enPeligro: resumen.disponible < 0
                    )
                    FilaConMonto(
                        titulo: "Días hasta el \(resumen.fechaLimite.diaYMes)",
                        monto: "\(resumen.diasRestantes)"
                    )
                    FilaConMonto(
                        titulo: "Puedes gastar por día",
                        monto: resumen.disponiblePorDia.enMoneda()
                    )
                } footer: {
                    Text("Lo que te queda entre los días que faltan. Si no te alcanza, por día queda en $0.00.")
                }
                .filaDeLista()
            }
            .fondoDePantalla()
            .navigationTitle("Cómo se calcula")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { cerrar() }
                }
            }
        }
    }
}

#Preview {
    let contenedor = DatosDeEjemplo.contenedor

    DesgloseView(resumen: .deEjemplo(contenedor))
        .modelContainer(contenedor)
}

#Preview("Horizontal", traits: .landscapeLeft) {
    let contenedor = DatosDeEjemplo.contenedor

    DesgloseView(resumen: .deEjemplo(contenedor))
        .modelContainer(contenedor)
        .preferredColorScheme(.dark)
}
