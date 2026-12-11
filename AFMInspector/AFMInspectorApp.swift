import SwiftUI
import UIKit
import FoundationModels

@main
struct AFMInspectorApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var report = "尚未检测"
    @State private var isChecking = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("Apple Foundation Model")
                    .font(.largeTitle.bold())

                Text("读取当前设备由系统提供的设备端模型版本。")
                    .foregroundStyle(.secondary)

                GroupBox("检测结果") {
                    Text(report)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding(.vertical, 6)
                }

                Button {
                    inspectModel()
                } label: {
                    if isChecking {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("重新检测")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isChecking)

                Spacer()

                Text("检测使用 Apple FoundationModels 官方 API。结果反映系统报告的模型变体，不代表模型性能测试。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("AFM Inspector")
            .task {
                inspectModel()
            }
        }
    }

    private func inspectModel() {
        isChecking = true
        report = "正在读取系统模型状态……"

        let model = SystemLanguageModel.default
        var lines: [String] = []
        lines.append("系统版本：\(UIDevice.current.systemVersion)")
        lines.append("设备：\(UIDevice.current.model)")

        switch model.availability {
        case .available:
            lines.append("可用状态：Available")

            if #available(iOS 27.0, *) {
                let variant = model.variant
                switch variant {
                case .core3:
                    lines.append("模型变体：AFM 3 Core")
                case .coreAdvanced3:
                    lines.append("模型变体：AFM 3 Core Advanced")
                @unknown default:
                    lines.append("模型变体：\(String(describing: variant))")
                }
                lines.append("API 标识：\(String(describing: variant))")
            } else {
                lines.append("模型变体：当前系统版本不提供 variant 属性")
            }

            lines.append("上下文容量：\(model.contextSize) tokens")

        case .unavailable(let reason):
            lines.append("可用状态：Unavailable")
            lines.append("原因：\(String(describing: reason))")
            lines.append("请确认 Apple Intelligence 已开启，且设备端模型已准备就绪。")
        }

        report = lines.joined(separator: "\n")
        isChecking = false
    }
}
