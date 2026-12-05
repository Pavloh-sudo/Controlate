//
//  GuiaView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftUI

// repite la explicación de cada pestaña sin volver a pedir datos
struct GuiaView: View {
    @Environment(\.dismiss) private var cerrar

    private let pestanas: [(nombre: String, icono: String, pregunta: String, detalle: String)] = [
        ("Inicio", "house", "¿Cómo voy?", "Cuánto puedes gastar hoy, tus avisos y el saldo de tus cuentas."),
        ("Movimientos", "list.bullet.rectangle", "¿En qué se fue?", "Registra tus gastos, ingresos y transferencias."),
        ("Futuro", "chart.line.uptrend.xyaxis", "¿Qué viene?", "Los cobros antes de tu próximo ingreso y si te alcanza para una compra."),
        ("Suscripciones", "calendar.badge.clock", "¿Qué me cobran?", "Tus suscripciones y cargos fijos, con aviso antes de cada cobro."),
        ("Metas", "flag", "¿Para qué ahorro?", "Tus metas de ahorro y tu colchón para imprevistos.")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(pestanas, id: \.nombre) { pestana in
                        Label {
                            VStack(alignment: .leading, spacing: Tema.Espacio.xs) {
                                Text("\(pestana.nombre): \(pestana.pregunta)")
                                    .font(.headline)
                                    .foregroundStyle(Tema.Paleta.tinta)
                                Text(pestana.detalle)
                                    .font(.subheadline)
                                    .foregroundStyle(Tema.Paleta.tintaSuave)
                            }
                        } icon: {
                            Image(systemName: pestana.icono)
                                .foregroundStyle(Tema.Paleta.acento)
                        }
                        .padding(.vertical, Tema.Espacio.xs)
                    }
                } footer: {
                    Text("Los ajustes y esta ayuda están en el botón de engrane de Inicio.")
                }
                .filaDeLista()
            }
            .fondoDePantalla()
            .navigationTitle("Guía")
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
    GuiaView()
}

#Preview("Horizontal", traits: .landscapeLeft) {
    GuiaView()
        .preferredColorScheme(.dark)
}
