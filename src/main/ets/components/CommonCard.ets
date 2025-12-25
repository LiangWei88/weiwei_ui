/**
 * 通用卡片容器组件
 * 
 * @description
 * 提供统一的圆角、阴影、背景色和边框样式，用于包裹内容块。
 * 
 * @example
 * CommonCard({ 
 *   paddingSize: 16, 
 *   radius: 12,
 *   bgColor: '#F5F5F5' // 注意属性名为 bgColor 而非 backgroundColor
 * }) {
 *   Text('卡片内容')
 * }
 */
@Component
export struct CommonCard {
  @BuilderParam content: () => void
  
  // 样式属性
  @Prop paddingSize: number = 12
  @Prop radius: number = 12
  @Prop shadowColor: string = '#00000010'
  @Prop shadowRadius: number = 4
  @Prop bgColor: ResourceColor = '#FFFFFF'

  build() {
    Column() {
      this.content()
    }
    .width('100%')
    .padding(this.paddingSize)
    .borderRadius(this.radius)
    .backgroundColor(this.bgColor)
    .shadow({ radius: this.shadowRadius, color: this.shadowColor, offsetY: 2 })
    .border({ width: 1, color: '#EBEEF5' }) // 统一添加一个淡边框，增加层次感
  }
}
