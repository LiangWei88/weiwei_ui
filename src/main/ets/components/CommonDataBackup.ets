import promptAction from '@ohos.promptAction'
import pasteboard from '@ohos.pasteboard'
import { picker } from '@kit.CoreFileKit'
import { common } from '@kit.AbilityKit'
import { FileUtils } from '@weiwei/utils'

/**
 * 通用数据备份组件
 * 
 * @description
 * 提供标准化的数据导出（预览、复制、保存文件）和导入（粘贴、选择文件）功能。
 * 业务方只需提供数据获取和数据恢复的回调即可。
 * 
 * @example
 * CommonDataBackup({
 *   exportFileName: 'diary_backup.json',
 *   onProvideExportData: () => {
 *     return this.store.exportAll()
 *   },
 *   onImportData: (data: Object) => {
 *     this.store.importAll(data as MyDataType)
 *   }
 * })
 * 
 * @recommendation 数据格式建议
 * 虽然本组件支持任意 JSON 对象，但为了保证数据的长期兼容性，建议采用以下结构：
 * interface BackupData {
 *   version: number;      // 数据版本号，用于处理迁移
 *   savedAt: number;      // 导出时间戳
 *   data: AnyData;        // 实际业务数据
 *   appName?: string;     // (可选) 应用标识，防止误导入其他应用数据
 * }
 */
@Component
@Reusable
export struct CommonDataBackup {
  // 默认导出文件名
  @Prop exportFileName: string = 'backup.json'
  
  // 导出数据提供者：返回要导出的对象
  onProvideExportData: () => Object = () => { return new Object() }
  
  // 导入数据处理器：接收解析后的对象
  // 如果抛出异常，组件会捕获并提示错误
  onImportData: (data: Object) => void = () => {}

  // 内部状态
  @State exportText: string = ''
  @State importText: string = ''

  // 获取 UIAbility 上下文
  private getAbilityContext(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext
  }

  // 刷新导出预览
  private refreshExportPreview(): void {
    try {
      const data = this.onProvideExportData()
      this.exportText = JSON.stringify(data, null, 2)
      promptAction.openToast({ message: $r('app.string.toast_export_preview_ready') })
    } catch (e) {
      const err = e as Error
      promptAction.openToast({ message: err.message })
    }
  }

  // 处理文件上传
  private async handleUploadJson(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = this.getAbilityContext()
      const documentViewPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker(ctx)
      const opt: picker.DocumentSelectOptions = new picker.DocumentSelectOptions()
      opt.maxSelectNumber = 1
      opt.fileSuffixFilters = ['JSON(.json)|.json']
      
      const uris: Array<string> = await documentViewPicker.select(opt)
      if (!uris || uris.length === 0) {
        promptAction.openToast({ message: $r('app.string.toast_import_failed') })
        return
      }
      
      const txt: string = FileUtils.readAllTextFromUri(uris[0])
      // 预检查 JSON 格式
      try {
        const parsed: Object = JSON.parse(txt) as Object
        if (!parsed || typeof parsed !== 'object') {
           throw new Error('Invalid JSON')
        }
      } catch (e) {
        promptAction.openToast({ message: $r('app.string.toast_import_failed') })
        return
      }

      this.importText = txt
      promptAction.openToast({ message: $r('app.string.toast_read_success_pending_import') })
    } catch (e) {
      const err = e as Error
      promptAction.openToast({ message: err.message })
    }
  }

  // 处理文件下载
  private async handleDownloadJson(): Promise<void> {
    try {
      if (!this.exportText || this.exportText.length === 0) {
        promptAction.openToast({ message: $r('app.string.toast_no_export_data') })
        return
      }
      
      const ctx: common.UIAbilityContext = this.getAbilityContext()
      const documentViewPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker(ctx)
      const saveOpt: picker.DocumentSaveOptions = new picker.DocumentSaveOptions()
      saveOpt.newFileNames = [this.exportFileName]
      saveOpt.fileSuffixChoices = ['JSON(.json)|.json']
      
      const expectedName: string = saveOpt.newFileNames && saveOpt.newFileNames.length > 0 ? saveOpt.newFileNames[0] : '导出文件'
      const uris: Array<string> = await documentViewPicker.save(saveOpt)
      
      if (!uris || uris.length === 0) {
        promptAction.openToast({ message: $r('app.string.toast_export_failed') })
        return
      }
      
      const ok: boolean = FileUtils.writeTextToUri(uris[0], this.exportText)
      if (ok) {
        const realName: string = FileUtils.extractFileName(uris[0]) || expectedName
        promptAction.openToast({ message: $r('app.string.toast_export_file_success_fmt', realName) })
      } else {
        promptAction.openToast({ message: $r('app.string.toast_export_failed') })
      }
    } catch (e) {
      const err = e as Error
      promptAction.openToast({ message: err.message })
    }
  }

  @Builder ExportPanel() {
    Column() {
      Text($r('app.string.backup_title_export'))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 8 })
      Flex({
        direction: FlexDirection.Row,
        wrap: FlexWrap.Wrap,
        justifyContent: FlexAlign.SpaceBetween,
        alignItems: ItemAlign.Center
      }) {
        Button($r('app.string.btn_export'))
          .onClick(() => {
            this.refreshExportPreview()
          })
          .height(32)
          .fontSize(14)
          .width(120)
          .margin({ right: 8, bottom: 8 })
        Button($r('app.string.btn_copy'))
          .onClick(() => {
            try {
              if (!this.exportText || this.exportText.length === 0) {
                promptAction.openToast({ message: $r('app.string.toast_no_export_data') })
                return
              }
              const pb = pasteboard.getSystemPasteboard()
              const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.exportText)
              pb.setData(data)
              promptAction.openToast({ message: $r('app.string.toast_copy_success') })
            } catch (e) {
              const err = e as Error
              promptAction.openToast({ message: err.message })
            }
          })
          .height(32)
          .fontSize(14)
          .width(120)
          .margin({ right: 8, bottom: 8 })
          .enabled(this.exportText.length > 0)
        Button($r('app.string.btn_download_file'))
          .onClick(() => {
            this.handleDownloadJson()
          })
          .height(32)
          .fontSize(14)
          .width(120)
          .margin({ right: 8, bottom: 8 })
          .enabled(this.exportText.length > 0)
        Button($r('app.string.btn_clear'))
          .onClick(() => {
            this.exportText = ''
          })
          .height(32)
          .fontSize(14)
          .width(120)
          .margin({ right: 8, bottom: 8 })
          .enabled(this.exportText.length > 0)
      }
      .width('100%')
      .margin({ bottom: 8 })
      Text($r('app.string.label_json_preview'))
        .fontSize(12)
        .fontColor('#999999')
        .width('100%')
        .margin({ bottom: 4 })
      Scroll() {
        Text(this.exportText)
          .fontSize(12)
          .fontColor('#333333')
          .width('100%')
          .textAlign(TextAlign.Start)
      }
      .width('100%')
      .height(180)
      .backgroundColor('#F7F7F7')
      .border({ width: 1, color: '#E5E5E5' })
      .margin({ bottom: 16 })
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .border({ width: 1, color: '#EEEEEE' })
    .margin({ bottom: 12 })
  }

  @Builder ImportPanel() {
    Column() {
      Text($r('app.string.backup_title_import'))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 8 })
      TextArea({ text: this.importText, placeholder: $r('app.string.hint_paste_json') })
        .onChange((val) => this.importText = val)
        .width('100%')
        .height(180)
        .backgroundColor('#F7F7F7')
        .fontSize(12)
        .border({ width: 1, color: '#E5E5E5' })
        .margin({ bottom: 12 })
      Flex({
        direction: FlexDirection.Row,
        wrap: FlexWrap.Wrap,
        justifyContent: FlexAlign.SpaceBetween,
        alignItems: ItemAlign.Center
      }) {
        Button($r('app.string.btn_upload_file'))
          .onClick(() => {
            this.handleUploadJson()
          })
          .height(32)
          .fontSize(14)
          .width(120)
          .margin({ right: 8, bottom: 8 })
        Button($r('app.string.btn_import'))
          .onClick(() => {
            try {
              if (!this.importText) {
                 return
              }
              const parsed: Object = JSON.parse(this.importText) as Object
              if (!parsed) {
                throw new Error('格式错误')
              }
              // 调用外部传入的导入逻辑
              this.onImportData(parsed)
              promptAction.openToast({ message: $r('app.string.toast_import_success') })
            } catch (e) {
              const err = e as Error
              // 如果外部 onImportData 抛出异常，这里也会捕获
              promptAction.openToast({ message: err.message || $r('app.string.toast_import_failed') })
            }
          })
          .height(32)
          .fontSize(14)
          .width(120)
          .margin({ right: 8, bottom: 8 })
          .enabled(this.importText.length > 0)
        Button($r('app.string.btn_clear'))
          .onClick(() => {
            this.importText = ''
          })
          .height(32)
          .fontSize(14)
          .width(120)
          .margin({ right: 8, bottom: 8 })
          .enabled(this.importText.length > 0)
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .border({ width: 1, color: '#EEEEEE' })
  }

  build() {
    Scroll() {
      Column() {
        this.ExportPanel()
        this.ImportPanel()
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }
}
