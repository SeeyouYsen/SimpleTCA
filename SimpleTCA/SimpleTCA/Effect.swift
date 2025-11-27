import Foundation

/// Effect<Action>
///
/// 在 TCA 思想中，Effect 表示 "副作用"（side effect）——也就是 reducer 不直接执行
/// 的异步/外部交互，而是返回一个描述性的对象，由 Store 在之后运行它。
///
/// 这个 demo 中的 `Effect` 是一个极简实现，核心是一个闭包 `run`：
/// - `run` 的签名是 `(@escaping (Action) -> Void) -> Void`，也就是说它接受一个
///   `send` 闭包，`send` 用来把异步发生的 `Action` 再次发回 Store。
/// - `run` 本身是被 Effect 持有并可能在 reducer 返回后很久才执行（因此 `run` 是 @escaping）。
/// - `send` 参数也常常会被 `run` 内部的异步回调捕获并在将来调用（因此 `send` 也是 escaping）。
///
/// 设计意图要点：
/// - 把副作用从 reducer 中抽离，让 reducer 保持纯粹（只根据 action 修改 state 并返回 Effect）。
/// - Effect 可以表示延迟、网络请求、计时器、通知等行为；在完成时通过 `send` 回传新的 Action。
/// - 为了示例简洁，这个 Effect 没有内建的取消/标识机制；生产级实现通常会支持取消 token、组合和调度器注入。
public struct Effect<Action> {
    /// run: 具体执行副作用的闭包。
    /// 它接收一个 `send` 回调，副作用在适当时机调用 `send(action)` 来把 action 发回 store。
    let run: (@escaping (Action) -> Void) -> Void

    public init(run: @escaping (@escaping (Action) -> Void) -> Void) {
        self.run = run
    }

    // MARK: - Convenience constructors

    /// 表示没有副作用的 Effect（空操作）。Reducer 常常返回 `[]` 或 `[.none()]`。
    public static func none() -> Effect {
        Effect { _ in }
    }

    /// fire-and-forget: 在后台队列异步执行闭包，但不会向 Store 发送任何 Action。
    /// 常用于日志记录、无返回值的后台任务等场景。
    public static func fireAndForget(_ work: @escaping () -> Void) -> Effect {
        Effect { _ in
            DispatchQueue.global().async {
                work()
            }
        }
    }

    /// delay: 一个简单的延迟效果实现，等待指定秒数后发送一个由 `action()` 生成的 Action。
    /// 注意：这个实现使用 `DispatchQueue.global().asyncAfter`，演示目的明确但不可取消。
    /// 在生产中建议把调度/延迟注入到 `Environment`，或使用可取消的机制（Combine/Task 等）。
    public static func delay(_ seconds: TimeInterval, action: @escaping () -> Action) -> Effect {
        Effect { send in
            DispatchQueue.global().asyncAfter(deadline: .now() + seconds) {
                send(action())
            }
        }
    }
}
