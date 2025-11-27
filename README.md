# SimpleTCA

这是一个极简的 TCA（The Composable Architecture）概念学习 Demo，通过一个简单的计数器应用演示 TCA 的核心要素：State、Action、Reducer、Effect 和 Store，以及 View 如何与状态交互。

## 项目说明

- **目的**: 通过一个计数器示例展示 TCA 的基本数据流，帮助理解如何在 SwiftUI 中使用 TCA 管理状态和副作用。
- **功能**: 计数器支持增减、重置，以及延迟增量（演示异步 Effect）。
- **语言 / 平台**: Swift + SwiftUI，使用 Xcode 打开并运行。


## 关键文件说明

- `SimpleTCA/SimpleTCAApp.swift`: 应用入口，启动 SwiftUI 应用并显示 `DemoView`。
- `SimpleTCA/SimpleTCA/DemoFeature.swift`: 定义计数器相关的 `CounterState`、`CounterAction`、`CounterEnvironment` 和 `counterReducer`。
- `SimpleTCA/SimpleTCA/DemoView.swift`: SwiftUI 视图，使用 `@ObservedObject` 绑定 `Store`，显示计数器并发送用户动作。
- `SimpleTCA/SimpleTCA/Reducer.swift`: 定义 `Reducer` 类型别名，描述 reducer 的签名和作用。
- `SimpleTCA/SimpleTCA/Effect.swift`: 定义 `Effect` 结构体，实现延迟等副作用。
- `SimpleTCA/SimpleTCA/Store.swift`: 实现 `Store` 类，管理状态、派发动作并执行 Effect。

## TCA 概念映射（简明）

- **State（状态）**: 如 `CounterState`，包含 `count` 和 `isLoading`，代表界面数据。
- **Action（动作）**: 如 `CounterAction`，枚举定义用户事件（increment、decrement 等）。
- **Reducer（还原器）**: `counterReducer` 纯函数，根据 Action 修改 State 并返回 Effect。
- **Effect（副作用）**: 处理异步操作，如延迟 1 秒后触发 increment。
- **Store（存储）**: 持有 State，提供 `send(_:)` 方法驱动数据流。

## 示例数据流

1. 用户点击 "+" 按钮，`DemoView` 调用 `store.send(.increment)`。
2. `Store` 调用 `counterReducer`，更新 `state.count += 1`，无 Effect 返回。
3. 用户点击 "Delayed +1 (1s)"，发送 `.delayedIncrement`。
4. `Reducer` 设置 `state.isLoading = true`，返回 `Effect.delay(1.0) { .increment }`。
5. `Store` 执行 Effect，1 秒后发送 `.increment`，再次更新计数并清除 loading。


## 参考资料

- Point-Free 的 The Composable Architecture（TCA）介绍与示例（英文）：https://github.com/pointfreeco/swift-composable-architecture

感谢使用本极简示例，祝学习愉快！
