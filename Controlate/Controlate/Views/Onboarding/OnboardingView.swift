//
//  OnboardingView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    let perfil: Perfil

    @Environment(\.modelContext) private var contexto

    @State private var configuracion = ConfiguracionInicial()
    @State private var textoSaldo = ""
    @State private var textoIngreso = ""
    @State private var paso = 1
    @State private var pasosCompletos = 0
    @State private var mostrandoResumen = false

    var body: some View {
        if mostrandoResumen {
            ResumenOnboardingView(configuracion: configuracion, pasosCompletos: pasosCompletos)
        } else {
            NavigationStack {
                Form {
                    Section {
                        VStack(alignment: .leading, spacing: Tema.Espacio.s) {
                            Text("Paso \(paso) de 4")
                                .font(.subheadline)
                                .foregroundStyle(Tema.Paleta.tintaSuave)
                            ProgressView(value: Double(paso), total: 4)
                                .accessibilityHidden(true)
                            Text(titulo)
                                .font(.title2.bold())
                                .foregroundStyle(Tema.Paleta.tinta)
                                .accessibilityAddTraits(.isHeader)
                            Text(explicacion)
                                .foregroundStyle(Tema.Paleta.tintaSuave)
                        }
                        .listRowBackground(Color.clear)
                    }

                    switch paso {
                    case 1:
                        PasoSaldoView(configuracion: $configuracion, textoSaldo: $textoSaldo)
                    case 2:
                        PasoIngresoView(configuracion: $configuracion, textoIngreso: $textoIngreso)
                    case 3:
                        PasoCargosView(configuracion: $configuracion)
                    default:
                        PasoColchonView(configuracion: $configuracion)
                    }
                }
                .fondoDePantalla()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    if paso > 1 {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Atrás") { paso -= 1 }
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Saltar", action: terminar)
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: Tema.Espacio.s) {
                        if let problema {
                            Text(problema)
                                .font(.footnote)
                                .foregroundStyle(Tema.Paleta.peligro)
                                .multilineTextAlignment(.center)
                        }
                        Button(paso == 4 ? "Terminar" : "Siguiente", action: siguiente)
                            .buttonStyle(.principal)
                            .disabled(problema != nil)
                    }
                    .padding(Tema.Espacio.l)
                    .background(Tema.Paleta.fondo)
                }
            }
        }
    }

    private var titulo: String {
        switch paso {
        case 1: "¿Cuánto tienes hoy?"
        case 2: "¿Cuándo te pagan?"
        case 3: "¿Qué pagas cada mes?"
        default: "Tu colchón"
        }
    }

    private var explicacion: String {
        switch paso {
        case 1: "Empieza con la cuenta que más usas. Las demás las puedes agregar después en Inicio."
        case 2: "Con esto sabremos cuánto puedes gastar cada día hasta que vuelvas a cobrar."
        case 3: "Renta, luz, internet o suscripciones. Puedes dejarlo vacío y agregarlos después."
        default: "Es dinero apartado para imprevistos, medido en los meses de gastos que te cubriría."
        }
    }

    private var problema: String? {
        switch paso {
        case 1:
            if configuracion.nombreCuenta.trimmingCharacters(in: .whitespaces).isEmpty {
                return "Ponle un nombre, por ejemplo Débito"
            }
            if !textoSaldo.isEmpty && Decimal(textoDeMonto: textoSaldo) == nil {
                return configuracion.tipoCuenta == .credito ? "Escribe lo que debes solo con números, por ejemplo 2000.00" : "Escribe el saldo solo con números, por ejemplo 1250.50"
            }
            return nil
        case 2:
            let monto = Decimal(textoDeMonto: textoIngreso)
            if !textoIngreso.isEmpty && monto == nil {
                return "Escribe el monto solo con números, por ejemplo 9000.00"
            }
            if configuracion.frecuenciaIngreso != .variable && (monto ?? 0) <= 0 {
                return "Escribe cuánto te pagan, por ejemplo 9000.00"
            }
            return nil
        default:
            return nil
        }
    }

    private func siguiente() {
        pasosCompletos = max(pasosCompletos, paso)
        if paso < 4 {
            paso += 1
        } else {
            terminar()
        }
    }

    // guarda solo lo de los pasos en los que se tocó "Siguiente"
    private func terminar() {
        configuracion.nombreCuenta = configuracion.nombreCuenta.trimmingCharacters(in: .whitespaces)
        // en crédito se capturó lo que se debe: se guarda en negativo
        let saldo = Decimal(textoDeMonto: textoSaldo) ?? 0
        configuracion.saldoActual = configuracion.tipoCuenta == .credito ? -saldo : saldo
        configuracion.montoIngreso = Decimal(textoDeMonto: textoIngreso)
        if configuracion.frecuenciaIngreso != .variable && configuracion.proximoIngreso == nil {
            configuracion.proximoIngreso = Calendar.current.startOfDay(for: .now)
        }
        configuracion.guardar(en: contexto, perfil: perfil, pasosCompletos: pasosCompletos)
        mostrandoResumen = true
    }
}

#Preview {
    OnboardingView(perfil: Perfil())
        .modelContainer(for: [Perfil.self, Cuenta.self, Movimiento.self, Categoria.self, Suscripcion.self, Meta.self], inMemory: true)
}
