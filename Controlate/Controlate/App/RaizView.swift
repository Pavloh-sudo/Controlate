//
//  RaizView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct RaizView: View {
    @Environment(Navegacion.self) private var navegacion
    @Environment(\.scenePhase) private var fase

    @Query private var perfiles: [Perfil]
    @Query private var suscripciones: [Suscripcion]

    @State private var mostrandoGuia = false

    var body: some View {
        // la pestaña vive en Navegacion, así un aviso de Inicio puede cambiarla
        @Bindable var navegacion = navegacion

        TabView(selection: $navegacion.pestana) {
            Tab("Inicio", systemImage: "house", value: Pestana.inicio) {
                InicioView()
            }
            Tab("Movimientos", systemImage: "list.bullet.rectangle", value: Pestana.movimientos) {
                MovimientosView()
            }
            Tab("Futuro", systemImage: "chart.line.uptrend.xyaxis", value: Pestana.futuro) {
                FuturoView()
            }
            Tab("Suscripciones", systemImage: "calendar.badge.clock", value: Pestana.suscripciones) {
                SuscripcionesView()
            }
            Tab("Metas", systemImage: "flag", value: Pestana.metas) {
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
        // se vuelven a programar cuando cambia algo de una suscripción
        .task(id: suscripciones.map(\.huellaDeAviso)) {
            await Notificaciones.programar(para: suscripciones)
        }
        // y al regresar a la app
        .onChange(of: fase) {
            if fase == .active {
                Task { await Notificaciones.programar(para: suscripciones) }
            }
        }
    }
}

#Preview {
    RaizView()
        .modelContainer(DatosDeEjemplo.contenedor)
        .environment(Navegacion())
}
