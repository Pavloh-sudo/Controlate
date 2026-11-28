//
//  RaizView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct RaizView: View {
    var body: some View {
        TabView {
            Tab("Inicio", systemImage: "house") {
                InicioView()
            }
            Tab("Movimientos", systemImage: "list.bullet.rectangle") {
                MovimientosView()
            }
            Tab("Futuro", systemImage: "chart.line.uptrend.xyaxis") {
                FuturoView()
            }
            Tab("Suscripciones", systemImage: "calendar.badge.clock") {
                SuscripcionesView()
            }
            Tab("Metas", systemImage: "flag") {
                MetasView()
            }
        }
    }
}

#Preview {
    RaizView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
