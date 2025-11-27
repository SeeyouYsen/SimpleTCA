import Foundation
import Combine

/// Store 是 TCA 的运行时组件：
/// - 持有当前 `state`（并对外发布改变），
/// - 接收 `Action` 并调用 `Reducer` 更新 `state`，
/// - 执行 `Effect` 并在 effect 完成时把产生的 `Action` 再发回自己。
///
/// 这个简单实现使用 `ObservableObject` + `@Published` 来驱动 SwiftUI 的视图刷新。
/// 在真实项目中 Store 会更复杂（支持 scope、effect 取消、测试工具等）。
public final class Store<State, Action, Environment>: ObservableObject {
    // @Published 会自动在 state 改变时发出通知，SwiftUI 订阅了 objectWillChange
    // 并在接收到事件后重新计算使用该 store 的视图 body。
    @Published public private(set) var state: State

    // reducer 和 environment 是不可变的运行时依赖。
    private let reducer: Reducer<State, Action, Environment>
    private let environment: Environment

    public init(initialState: State,
                reducer: @escaping Reducer<State, Action, Environment>,
                environment: Environment) {
        self.state = initialState
        self.reducer = reducer
        self.environment = environment
    }

    /// send(_:) 的执行流程：
    /// 1. 调用 reducer(&state, action, environment)，立即同步修改 state（纯本地变更）。
    /// 2. reducer 返回一個 Effect 列表，Store 负责依次运行它们。
    /// 3. 当 effect 在未来某个时刻调用 `send(action)` 时，Store 会再次接收该 action。
    ///
    /// 线程与内存注意：
    /// - Effect 的回调可能在后台线程执行；这里在接收 effect 回调时使用
    ///   `DispatchQueue.main.async` 把处理调回主线程，保证对 state 的修改发生在主线程。
    /// - 在把 `send` 传给 effect 时使用 `[weak self]`，可以避免 effect 的异步闭包
    ///   强引用 store 导致的 retain cycle（effect -> send -> store -> effect）。
    public func send(_ action: Action) {
        let effects = reducer(&state, action, environment)
        for effect in effects {
            effect.run { [weak self] action in
                DispatchQueue.main.async {
                    // 使用可选 self 确保如果 store 已被释放，不会触发崩溃
                    self?.send(action)
                }
            }
        }
    }
}

// 备注：
// - 为了更严格的线程保证，可以把 Store 或 send 标注为 @MainActor（需要 Swift 并发支持），
//   例如 `@MainActor public final class Store<...>`。这会把对 state 的所有访问约束到主 actor 上。
// - 若要支持 effect 取消/标识，可以扩展 Effect 和 Store（例如保存 in-flight 任务并在需要时取消）。
