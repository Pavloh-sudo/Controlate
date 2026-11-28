//
//  InicioView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct InicioView: View {
    @Query(filter: #Predicate<Cuenta> { $0.archivada == false }, sort: \Cuenta.nombre)
    private var cuentas: [Cuenta]

    var body: some View {
        NavigationStack {
            Group {
                if cuentas.isEmpty {
                    ContentUnavailableView(
                        "Aún no tienes cuentas",
                        systemImage: "banknote",
                        description: Text("Aquí verás cuánto puedes gastar hoy. Empieza con tu efectivo o tu tarjeta.")
                    )
                } else {
                    List {
                        Section {
                            ForEach(cuentas) { cuenta in
                                FilaConMonto(
                                    titulo: cuenta.nombre,
                                    detalle: cuenta.tipo.nombre,
                                    monto: cuenta.saldoInicial.enMoneda()
                                )
                            }
                            .filaDeLista()
                        } header: {
                            Text("Cuentas")
                        } footer: {
                            Text("Saldo con el que registraste cada cuenta.")
                        }
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Inicio")
            .navigationSubtitle("¿Cómo voy?")
        }
    }
}

#Preview("Vacío") {
    InicioView()
        .modelContainer(for: [Cuenta.self, Movimiento.self, Categoria.self, Suscripcion.self], inMemory: true)
}

#Preview("Con datos") {
    InicioView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
