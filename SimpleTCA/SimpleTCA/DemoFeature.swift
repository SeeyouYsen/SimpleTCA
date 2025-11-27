import Foundation

// MARK: - State
/// CounterState 保存界面所需的最小状态。
///
/// 设计要点：
/// - 推荐使用值类型（struct），这样 reducer 的 inout 修改更可预测且更易测试。
/// - 把 UI 表示相关的短期状态（例如 isLoading）放在 state 中，而不是 environment。
public struct CounterState {
    /// 当前计数
    public var count: Int = 0

    /// 标记是否有未完成的延迟/异步操作（用于展示 ProgressView）
    public var isLoading: Bool = false

    public init(count: Int = 0, isLoading: Bool = false) {
        self.count = count
        self.isLoading = isLoading
    }
}

// MARK: - Action
/// CounterAction 表示用户或副作用产生的所有事件。
///
/// 使用 enum 的好处是可以通过 switch 做穷尽匹配，确保 reducer 覆盖所有事件。
public enum CounterAction {
    case increment
    case decrement
    case reset
    /// delayedIncrement 是一个“意图”：立即把 UI 标记为 loading，
    /// 同时返回一个 Effect，让 Store 在将来（示例中 1 秒后）发出 `.increment`。
    case delayedIncrement
}

// MARK: - Environment
/// CounterEnvironment 用来注入副作用相关的依赖，例如调度器、网络客户端或延迟函数。
///
/// 当前 demo 中环境为空（占位），主要目的是展示结构。
public struct CounterEnvironment {
    // kept simple for demo — could include schedulers, API clients, etc.
    public init() {}
}

// MARK: - Reducer
/// counterReducer 是纯函数：根据 action 修改 state 并返回 effect 列表。
///
/// 说明 `delayedIncrement` 分支的流程：
/// 1. 立即把 `state.isLoading = true`，UI 会立刻显示 loading 指示器；
/// 2. 返回一个 `Effect.delay(1.0) { .increment }`，表示在 1s 后触发 `.increment`；
/// 3. Store 会执行 Effect，在 1s 后调用 `send(.increment)`，此时 reducer 的 `.increment`
///    分支会将 `count` 加一并把 `isLoading` 设为 false，从而恢复 UI。
public let counterReducer: Reducer<CounterState, CounterAction, CounterEnvironment> = { state, action, _ in
    switch action {
    case .increment:
        state.count += 1
        state.isLoading = false
        return []

    case .decrement:
        state.count -= 1
        return []

    case .reset:
        state.count = 0
        state.isLoading = false
        return []

    case .delayedIncrement:
        // 把即时 UI state 置为 loading，然后返回描述性 effect
        state.isLoading = true
        return [Effect.delay(1.0) { .increment }]
    }
}
