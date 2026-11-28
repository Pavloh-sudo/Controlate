//
//  RaizView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct RaizView: View {
    @Query private var perfiles: [Perfil]

    @State private var mostrandoGuia = false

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
        // se decide al abrir; el resumen cierra la guía cuando el usuario toca "Empezar"
        .onAppear {
            mostrandoGuia = perfiles.first?.onboardingTerminado == false
        }
        .fullScreenCover(isPresented: $mostrandoGuia) {
            if let perfil = perfiles.first {
                OnboardingView(perfil: perfil)
            }
        }
    }
}

#Preview {
    RaizView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
