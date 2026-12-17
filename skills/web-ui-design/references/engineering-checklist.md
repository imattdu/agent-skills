# 前端交互、无障碍与工程防破版审查清单

本文件用于两类场景：
1. **开发自查**：编写交互组件、表单、弹窗、数据表格、响应式页面时的硬底线；
2. **UI 审查模式（Audit）**：审阅已有前端代码时逐项核对，按文末 `file:line` 精简格式输出。

---

## 1. 语义 HTML 与无障碍（Accessibility）

- **正确元素语义**：触发动作使用 `<button type="button|submit">`，页面跳转使用 `<a href>` / `<Link>`，**禁止用 `<div onClick>` 或 `<span onClick>` 充当按钮或链接**。
- **无文字按钮与图标**：纯图标按钮必须提供 `aria-label`（或 `sr-only` 文本）；纯装饰性 SVG 图标加 `aria-hidden="true"`。
- **图片与媒体**：有意义图片必须带准确 `alt`，纯装饰图设 `alt=""`；标题层级保持连贯 `<h1>`–`<h6>`，锚点标题配 `scroll-margin-top`。
- **异步反馈可感知**：Toast、校验提示、后台状态更新使用 `aria-live="polite"`（紧急错误用 `role="alert"`）。
- **禁止锁死缩放**：严禁在 viewport meta 中写 `user-scalable=no` 或 `maximum-scale=1`。

## 2. 焦点、触控与浮层交互

- **焦点永远可见**：所有可交互元素必须有清晰 `:focus-visible` 样式（如 `focus-visible:ring-2`）；**禁止直接写 `outline: none` / `outline-none` 而不提供替代焦点环**。
- **移动端触控热区**：主要按钮、导航项、复选框/开关的可点击热区不少于 `44×44px`（视觉尺寸可小，但点击区域需用 padding/伪元素撑够），Checkbox/Radio 与其文案共享完整点击区。
- **弹窗 / 抽屉 / 吸顶栏**：
  - 弹窗与抽屉滚动容器加 `overscroll-behavior: contain` 防止穿透滚动底层页面；支持 `Esc` 关闭，关闭后焦点返回触发按钮；
  - Sticky 顶部栏/底部栏不得遮挡当前聚焦元素或主操作按钮。
- **键盘与指针并存**：任何依赖悬停（hover）或滑动手势才可见的关键操作，必须提供点击/触控及键盘可达路径。

## 3. 表单与操作反馈

- **输入规范**：所有表单项关联 `<label>`（`htmlFor` 或包裹）；按数据类型设正确 `type`（`email` / `tel` / `url` / `number`）与 `inputmode`；账号/验证码/邮箱等字段关闭拼写检查（`spellCheck={false}`）；合理设置 `autocomplete`。
- **绝不干扰用户粘贴**：禁止在输入框拦截 `onPaste` 并 `preventDefault()`。
- **校验与提交**：
  - 提交按钮在发起请求前保持可用（不提前莫名置灰让用户摸不着头脑），请求中显示加载状态并防止重复提交；
  - 校验错误贴近对应字段内联展示，且提示“怎么修”而不只说“格式错误”；提交失败时自动聚焦到第一个出错字段。
- **高危与未保存保护**：删除/重置等不可逆操作需明确二次确认；含大量输入的长表单在未保存离开前给出提示。

## 4. 内容溢出、四态与中文防破版

- **四态完整**：数据列表、详情页与表单必须明确处理 **Loading**（骨架屏与真实内容等高，避免加载完大幅跳动）、**Empty**（有说明与下一步引导）、**Error**（写清原因并提供重试按钮）、**Overflow**（极端长短内容不破版）。
- **Flex / Grid 截断防坑**：在 Flex 容器内使用 `truncate` / `overflow-hidden` / `text-ellipsis` 的子元素，**必须加 `min-w-0`**，否则长文本或无空格 URL 会撑爆容器。
- **中英文混排与极值测试**：对长中文标题、超长英文/URL（配 `break-words` 或 `overflow-wrap: anywhere`）、超大数字/金额与多行表头提前做换行或 `line-clamp` 约束。

## 5. 图片、动效与性能卫生

- **防布局抖动（CLS）**：`<img>` 与媒体容器必须显式指定 `width`/`height` 或 `aspect-ratio`；首屏主图设高优先级加载，首屏以下图片设 `loading="lazy"`。
- **动效规范**：
  - **禁止 `transition: all`**，必须显式列出过渡属性；
  - 仅动画合成层属性（`transform`、`opacity`），不动画 `width`/`height`/`top`/`left`；
  - 所有非必要动画尊重 `@media (prefers-reduced-motion: reduce)`，长循环装饰动效在降噪模式下停止，交互动画随时可被打断。
- **列表与渲染**：超过 50 项的长列表考虑虚拟滚动或 `content-visibility: auto`；不在渲染逻辑中同步读取 `getBoundingClientRect` / `offsetHeight` 触发强制回流；日期与数字使用 `Intl.*` 格式化并注意 SSR/CSR hydration 一致性。

---

## 6. UI 审查模式（Audit）输出格式

当用户要求审查已有页面或前端代码（而非直接重写）时，按文件分组、用精简的 `file:line` 格式输出，高信噪比、不堆废话：

```text
## src/components/OrderModal.tsx
src/components/OrderModal.tsx:18 - 弹窗滚动容器缺少 overscroll-behavior: contain
src/components/OrderModal.tsx:42 - 纯图标关闭按钮缺少 aria-label
src/components/OrderModal.tsx:67 - 使用了 transition: all → 改为显式列出 transform/opacity

## src/components/Header.tsx
src/components/Header.tsx:29 - <div onClick> 用于导航跳转 → 改为 <a>/<Link>
src/components/Header.tsx:51 - Flex 子项使用 truncate 但缺少 min-w-0

## src/components/StatsCard.tsx
✓ pass
```
