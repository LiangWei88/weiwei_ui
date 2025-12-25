import { SymbolGlyphModifier } from '@kit.ArkUI'

/**
 * Tab页签基础信息接口
 * @property title - 页签标题（支持字符串或资源引用）
 * @property icon - 页签图标资源（推荐使用 SymbolGlyph 资源）
 */
export interface TabItemInfo {
  title: ResourceStr
  icon: Resource
}

/**
 * 通用底部导航栏 Tab 构建器
 * 
 * @description
 * 统一了应用内底部导航栏的样式（上图标+下文字），封装了选中态/未选中态的颜色切换逻辑。
 * 默认选中色为 #007DFF (华为蓝)，未选中色为 #999999 (灰色)。
 * 
 * @param item - Tab页签的基本信息(标题和图标)
 * @param isSelected - 当前是否处于选中状态
 * 
 * @example
 * // 在 @Entry 组件中使用:
 * @State currentIndex: number = 0
 * 
 * // 定义构建函数代理
 * @Builder tabLabel(title: string, icon: Resource, index: number) {
 *   CommonTabBuilder({ title, icon }, this.currentIndex === index)
 * }
 * 
 * // 在 build() 中使用
 * Tabs({ index: this.currentIndex }) {
 *   TabContent() { ... }
 *     .tabBar(this.tabLabel('首页', $r('sys.symbol.house'), 0))
 * }
 */
@Builder
export function CommonTabBuilder(item: TabItemInfo, isSelected: boolean) {
  Column() {
    SymbolGlyph(item.icon)
      .fontSize(28)
      .renderingStrategy(SymbolRenderingStrategy.SINGLE)
      .fontColor([isSelected ? '#007DFF' : '#999999'])
    
    Text(item.title)
      .fontSize(12)
      .fontWeight(FontWeight.Medium)
      .fontColor(isSelected ? '#007DFF' : '#999999')
      .margin({ top: 4 })
  }
  .justifyContent(FlexAlign.Center)
  .width('100%')
  .height('100%')
}
