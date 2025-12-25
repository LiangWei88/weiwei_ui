/**
 * 通用确认弹窗
 * 
 * @description
 * 标准化的二次确认弹窗，适用于删除、退出等需要用户明确确认的操作。
 * 
 * @example
 * deleteConfirmController: CustomDialogController = new CustomDialogController({
 *   builder: CommonConfirmDialog({
 *     title: '提示',
 *     message: '确定要删除这条记录吗？',
 *     confirmColor: '#F56C6C', // 危险操作用红色
 *     onConfirm: () => { 
 *       // 执行删除逻辑
 *     }
 *   }),
 *   autoCancel: true
 * })
 */
@CustomDialog
export struct CommonConfirmDialog {
  controller?: CustomDialogController
  title: string | Resource = '提示'
  message: string | Resource = ''
  confirmText: string | Resource = '确定'
  cancelText: string | Resource = '取消'
  confirmColor: ResourceColor = '#F56C6C' // 默认红色，用于危险操作
  onConfirm: () => void = () => {}
  onCancel: () => void = () => {}

  build() {
    Column({ space: 16 }) {
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#303133')
        .width('100%')
      
      if (this.message) {
        Text(this.message)
          .fontSize(16)
          .fontColor('#606266')
          .width('100%')
      }

      Row({ space: 12 }) {
        Button(this.cancelText)
          .type(ButtonType.Capsule)
          .backgroundColor('#F5F7FA')
          .fontColor('#909399')
          .onClick(() => {
            this.onCancel()
            if (this.controller) {
              this.controller.close()
            }
          })
          .layoutWeight(1)

        Button(this.confirmText)
          .type(ButtonType.Capsule)
          .backgroundColor(this.confirmColor)
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.onConfirm()
            if (this.controller) {
              this.controller.close()
            }
          })
          .layoutWeight(1)
      }
      .width('100%')
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
  }
}
