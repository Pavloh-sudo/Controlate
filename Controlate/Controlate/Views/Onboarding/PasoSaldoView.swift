//
//  PasoSaldoView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct PasoSaldoView: View {
    @Binding var configuracion: ConfiguracionInicial
    @Binding var textoSaldo: String

    private var esCredito: Bool {
        configuracion.tipoCuenta == .credito
    }

    var body: some View {
        Section {
            TextField("Nombre · obligatorio", text: $configuracion.nombreCuenta)
            Picker("Tipo", selection: $configuracion.tipoCuenta) {
                ForEach(TipoCuenta.allCases) { tipo in
                    Label(tipo.nombre, systemImage: tipo.icono)
                        .tag(tipo)
                }
            }
            CampoMonto(titulo: esCredito ? "Lo que debes" : "Saldo actual", texto: $textoSaldo, obligatorio: false)
        } footer: {
            Text(esCredito ? "Lo que debes hoy en la tarjeta. Si no debes nada, déjalo vacío." : "Si hoy está en ceros, deja el saldo vacío.")
        }
    }
}

#Preview {
    @Previewable @State var configuracion = ConfiguracionInicial()
    @Previewable @State var texto = ""

    Form {
        PasoSaldoView(configuracion: $configuracion, textoSaldo: $texto)
    }
}
