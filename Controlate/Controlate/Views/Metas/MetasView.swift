//
//  MetasView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct MetasView: View {
    @Environment(\.modelContext) private var contexto

    @Query(sort: \Meta.nombre)
    private var metas: [Meta]

    @State private var agregando = false
    @State private var editando: Meta?
    @State private var porBorrar: Meta?
    @State private var confirmandoBorrado = false

    var body: some View {
        NavigationStack {
            Group {
                if metas.isEmpty {
                    ContentUnavailableView {
                        Label("Aún no tienes metas", systemImage: "flag")
                    } description: {
                        Text("Aparta dinero para algo que quieres o arma tu colchón para imprevistos.")
                    } actions: {
                        Button("Agregar meta") { agregando = true }
                            .buttonStyle(.principal)
                    }
                } else {
                    List {
                        ForEach(metas) { meta in
                            Button {
                                editando = meta
                            } label: {
                                VStack(alignment: .leading, spacing: Tema.Espacio.s) {
                                    Text(meta.nombre)
                                        .foregroundStyle(Tema.Paleta.tinta)
                                    if meta.esColchon {
                                        Text("Para imprevistos")
                                            .font(.subheadline)
                                            .foregroundStyle(Tema.Paleta.tintaSuave)
                                    }
                                    ProgressView(value: avance(de: meta))
                                    Text("\(meta.aportado.enMoneda()) de \(meta.objetivo.enMoneda())")
                                        .font(.monto)
                                        .foregroundStyle(Tema.Paleta.tintaSuave)
                                }
                                .padding(.vertical, Tema.Espacio.xs)
                                .accessibilityElement(children: .combine)
                            }
                            .swipeActions {
                                Button("Borrar", systemImage: "trash") { pedirBorrar(meta) }
                                    .tint(.red)
                            }
                        }
                        .filaDeLista()
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Metas")
            .subtitulo("¿Para qué ahorro?")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Agregar meta", systemImage: "plus") { agregando = true }
                }
            }
            .sheet(isPresented: $agregando) {
                FormularioMetaView()
            }
            .sheet(item: $editando) { meta in
                FormularioMetaView(meta: meta)
            }
            .confirmationDialog(
                "¿Borrar esta meta?",
                isPresented: $confirmandoBorrado,
                titleVisibility: .visible,
                presenting: porBorrar
            ) { meta in
                Button("Borrar meta", role: .destructive) {
                    contexto.delete(meta)
                }
                Button("Cancelar", role: .cancel) {}
            } message: { meta in
                Text("Perderás el registro de los \(meta.aportado.enMoneda()) que llevas aportados a \(meta.nombre).")
            }
        }
    }

    // solo para la barra; el dinero se sigue manejando en Decimal
    private func avance(de meta: Meta) -> Double {
        guard meta.objetivo > 0 else { return 0 }
        return NSDecimalNumber(decimal: min(meta.aportado / meta.objetivo, 1)).doubleValue
    }

    private func pedirBorrar(_ meta: Meta) {
        if meta.aportado > 0 {
            porBorrar = meta
            confirmandoBorrado = true
        } else {
            contexto.delete(meta)
        }
    }
}

#Preview("Vacío") {
    MetasView()
        .modelContainer(for: [Meta.self], inMemory: true)
}

#Preview("Con datos") {
    MetasView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
