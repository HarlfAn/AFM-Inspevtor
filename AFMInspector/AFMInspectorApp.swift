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

                Text("读取系统报告的设备端模型变体。")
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
                        ProgressView().frame(maxWidth: .infinity)
                    } else {
                        Text("重新检测").frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isChecking)

                Spacer()

                Text("检测结果来自 Apple FoundationModels 公共 API；它显示系统提供的模型变体，不是性能跑分。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("AFM Inspector")
            .task { inspectModel() }
        }
    }

    private func inspectModel() {
        isChecking = true
        defer { isChecking = false }

        let model = SystemLanguageModel.default
        var lines = [
            "系统版本：\(UIDevice.current.systemVersion)",
            "设备类型：\(UIDevice.current.model)"
        ]

        switch model.availability {
        case .available:
            lines.append("可用状态：Available")

            if #available(iOS 27.0, *) {
                let variant = model.variant
                lines.append("模型变体：\(variant.displayName)")
                if variant == .core3 {
                    lines.append("识别结果：AFM 3 Core")
                } else if variant == .coreAdvanced3 {
                    lines.append("识别结果：AFM 3 Core Advanced")
                } else {
                    lines.append("识别结果：系统返回了未识别的新变体")
                }
            } else {
                lines.append("模型变体：当前系统 API 不提供精确变体字段")
            }

            lines.append("上下文容量：\(model.contextSize) tokens")

        case .unavailable(let reason):
            lines.append("可用状态：Unavailable")
            lines.append("原因：\(String(describing: reason))")
            lines.append("请确认 Apple Intelligence 已开启且模型已下载完成。")
        }

        report = lines.joined(separator: "\n")
    }
}
