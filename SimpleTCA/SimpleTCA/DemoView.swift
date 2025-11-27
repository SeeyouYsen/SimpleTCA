import SwiftUI

/// DemoView 展示了如何把 `Store` 绑定到 SwiftUI 视图：
/// - 使用 `@ObservedObject` 持有 store，使视图在 `state` 变化时刷新；
/// - 通过 `store.send(...)` 将用户动作转成 Action 发送给 Store（触发 reducer 与可能的 Effect）。
public struct DemoView: View {
    @ObservedObject public var store = Store(initialState: CounterState(), reducer: counterReducer, environment: CounterEnvironment())

    public var body: some View {
        VStack(spacing: 16) {
            Text("Counter (TCA Demo)")
                .font(.headline)

            // 直接从 store.state 中读取展示数据。
            // 当 reducer 更新 state（例如在 send(.increment) 后），@Published 会触发 UI 刷新。
            Text("Count: \(store.state.count)")
                .font(.largeTitle)

            // 根据 state 的 isLoading 显示进度
            if store.state.isLoading {
                ProgressView("Waiting...")
            }

            HStack(spacing: 12) {
                Button(action: { store.send(.decrement) }) {
                    Image(systemName: "minus.circle")
                        .font(.title)
                }

                Button(action: { store.send(.increment) }) {
                    Image(systemName: "plus.circle")
                        .font(.title)
                }
            }

            // 演示异步副作用：延迟 1 秒后由 Effect 触发 `.increment`。
            // 视图只负责发送意图（.delayedIncrement），真正的延迟逻辑由 Effect 实现并由 Store 执行。
            Button("Delayed +1 (1s)") {
                store.send(.delayedIncrement)
            }

            Button("Reset") {
                store.send(.reset)
            }

            Spacer()
        }
        .padding()
    }
}

struct DemoView_Previews: PreviewProvider {
    static var previews: some View {
        let store = Store(initialState: CounterState(), reducer: counterReducer, environment: CounterEnvironment())
        DemoView(store: store)
    }
}
