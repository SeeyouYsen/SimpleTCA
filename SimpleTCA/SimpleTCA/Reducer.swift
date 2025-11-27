import Foundation

/// Reducer 类型
///
/// 在 TCA 中，Reducer 是纯函数式的核心：它描述了 "在接收到某个 Action 时，如何
/// 修改当前的 State，并且可能产生副作用（Effect）"。
///
/// 签名说明：`(inout State, Action, Environment) -> [Effect<Action>]`
/// - `inout State`：以值语义（通常是 struct）传入并在内部被修改。使用 `inout` 可以
///   在 reducer 内直接修改 state 的字段，例如 `state.count += 1`。
/// - `Action`：表示用户意图或外部事件（通常用 enum 表示不同事件）。
/// - `Environment`：注入的依赖容器（例如网络客户端、调度器、时间源等），使 reducer
///   本身保持纯粹，不直接创建外部依赖。
/// - 返回值 `[Effect<Action>]`：描述 reducer 导致的副作用。通过返回 Effect，reducer
///   不直接执行副作用，而是把副作用交给 Store 执行，并在完成时通过 `send` 回传 Action。
///
/// 设计要点：
/// - 尽量让 reducer 保持同步与可预测：所有实时的 state 变化都在 reducer 内完成。
/// - 把异步/外部调用移入 Effect，以便测试时替换或模拟这些行为。
public typealias Reducer<State, Action, Environment> = (inout State, Action, Environment) -> [Effect<Action>]
