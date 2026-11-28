//
//  InicioView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct InicioView: View {
    @Environment(\.modelContext) private var contexto

    @Query(filter: #Predicate<Cuenta> { $0.archivada == false }, sort: \Cuenta.nombre)
    private var cuentas: [Cuenta]

    @State private var agregando = false
    @State private var editando: Cuenta?
    @State private var porBorrar: Cuenta?
    @State private var confirmandoBorrado = false

    private var total: Decimal {
        cuentas.reduce(Decimal.zero) { $0 + $1.saldoActual }
    }

    var body: some View {
        NavigationStack {
            Group {
                if cuentas.isEmpty {
                    ContentUnavailableView {
                        Label("Aún no tienes cuentas", systemImage: "banknote")
                    } description: {
                        Text("Aquí verás cuánto tienes. Empieza con tu efectivo o tu tarjeta.")
                    } actions: {
                        Button("Agregar cuenta") { agregando = true }
                            .buttonStyle(.principal)
                    }
                } else {
                    List {
                        Section {
                            FilaConMonto(titulo: "Total", monto: textoSaldo(total), enPeligro: total < 0)
                                .filaDeLista()
                        }

                        Section {
                            ForEach(cuentas) { cuenta in
                                Button {
                                    editando = cuenta
                                } label: {
                                    FilaConMonto(
                                        titulo: cuenta.nombre,
                                        detalle: cuenta.tipo.nombre,
                                        monto: textoSaldo(cuenta.saldoActual),
                                        enPeligro: cuenta.saldoActual < 0
                                    )
                                }
                                .swipeActions {
                                    Button("Borrar", systemImage: "trash") { pedirBorrar(cuenta) }
                                        .tint(.red)
                                }
                            }
                            .filaDeLista()
                        } header: {
                            Text("Cuentas")
                        } footer: {
                            Text("Saldo inicial más tus ingresos, menos tus gastos y con tus transferencias.")
                        }
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Inicio")
            .subtitulo("¿Cómo voy?")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Agregar cuenta", systemImage: "plus") { agregando = true }
                }
            }
            .sheet(isPresented: $agregando) {
                FormularioCuentaView()
            }
            .sheet(item: $editando) { cuenta in
                FormularioCuentaView(cuenta: cuenta)
            }
            .confirmationDialog(
                "¿Qué hacemos con esta cuenta?",
                isPresented: $confirmandoBorrado,
                titleVisibility: .visible,
                presenting: porBorrar
            ) { cuenta in
                Button("Borrar cuenta y \(textoMovimientos(de: cuenta))", role: .destructive) {
                    contexto.delete(cuenta)
                }
                Button("Archivar") {
                    cuenta.archivada = true
                }
                Button("Cancelar", role: .cancel) {}
            } message: { cuenta in
                Text("\(cuenta.nombre) tiene \(textoMovimientos(de: cuenta)). Si la archivas, deja de aparecer y conservas su historial.")
            }
        }
    }

    // el negativo lleva el signo menos tipográfico, no el guion
    private func textoSaldo(_ saldo: Decimal) -> String {
        saldo < 0 ? "−" + (-saldo).enMoneda() : saldo.enMoneda()
    }

    private func cantidadDeMovimientos(de cuenta: Cuenta) -> Int {
        cuenta.movimientos.count + cuenta.transferenciasRecibidas.count
    }

    private func textoMovimientos(de cuenta: Cuenta) -> String {
        let cantidad = cantidadDeMovimientos(de: cuenta)
        return cantidad == 1 ? "1 movimiento" : "\(cantidad) movimientos"
    }

    private func pedirBorrar(_ cuenta: Cuenta) {
        if cantidadDeMovimientos(de: cuenta) == 0 {
            contexto.delete(cuenta)
        } else {
            porBorrar = cuenta
            confirmandoBorrado = true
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
