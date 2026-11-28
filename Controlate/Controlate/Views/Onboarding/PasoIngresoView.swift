//
//  PasoIngresoView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct PasoIngresoView: View {
    @Binding var configuracion: ConfiguracionInicial
    @Binding var textoIngreso: String

    private var esVariable: Bool {
        configuracion.frecuenciaIngreso == .variable
    }

    private var hoy: Date {
        Calendar.current.startOfDay(for: .now)
    }

    private var fecha: Binding<Date> {
        Binding(
            get: { configuracion.proximoIngreso ?? hoy },
            set: { configuracion.proximoIngreso = $0 }
        )
    }

    // con ingreso variable la fecha es opcional
    private var conoceFecha: Binding<Bool> {
        Binding(
            get: { configuracion.proximoIngreso != nil },
            set: { configuracion.proximoIngreso = $0 ? hoy : nil }
        )
    }

    var body: some View {
        Section("¿Cada cuánto te pagan?") {
            Picker("Frecuencia", selection: $configuracion.frecuenciaIngreso) {
                ForEach(FrecuenciaIngreso.allCases) { frecuencia in
                    Text(frecuencia.nombre).tag(frecuencia)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        }

        Section {
            CampoMonto(titulo: "Monto habitual", texto: $textoIngreso, obligatorio: !esVariable)
            if esVariable {
                Toggle("Sé cuándo me pagan", isOn: conoceFecha)
            }
            if !esVariable || configuracion.proximoIngreso != nil {
                DatePicker("Próximo pago", selection: fecha, in: hoy..., displayedComponents: .date)
            }
        } footer: {
            if esVariable {
                Text("Si tu ingreso cambia mucho, puedes dejar el monto y la fecha vacíos.")
            }
        }
    }
}

#Preview {
    @Previewable @State var configuracion = ConfiguracionInicial()
    @Previewable @State var texto = ""

    Form {
        PasoIngresoView(configuracion: $configuracion, textoIngreso: $texto)
    }
}
