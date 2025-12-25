interface ChartPadding {
  top: number
  right: number
  bottom: number
  left: number
}

/**
 * 通用折线图组件
 * 
 * @description
 * 基于 Canvas 实现的轻量级折线图组件。
 * 
 * @example
 * CommonLineChart({
 *   data: [100, 120, 90, 150], // 数值数组
 *   labels: ['1月', '2月', '3月', '4月'], // 标签数组
 *   chartHeight: 200, // 高度 (可选)
 *   lineColor: '#FF0000' // 线条颜色 (可选)
 * })
 * 
 * @param data - 数据源数组 (number[])
 * @param labels - X轴标签数组 (string[])，长度应与 data 一致
 */
@Component
export struct CommonLineChart {
  // 数据源
  @Prop @Watch('onDataChanged') data: number[] = []
  @Prop @Watch('onDataChanged') labels: string[] = [] // X轴标签

  // 样式配置
  @Prop chartHeight: number = 300
  @Prop lineColor: string = '#409EFF'
  @Prop gradientStartColor: string = 'rgba(64, 158, 255, 0.3)'
  @Prop gradientEndColor: string = 'rgba(64, 158, 255, 0.05)'
  @Prop gridColor: string = '#EBEEF5'
  @Prop labelColor: string = '#909399'

  // 内部状态
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  @State canvasWidth: number = 0
  @State highlightIndex: number = -1

  onDataChanged() {
    this.draw()
  }

  build() {
    Column() {
      if (!this.data || this.data.length === 0) {
        this.EmptyView()
      } else {
        Stack() {
          Canvas(this.context)
            .width('100%')
            .height(this.chartHeight)
            .backgroundColor(Color.Transparent)
            .onAreaChange((oldValue: Area, newValue: Area) => {
              this.canvasWidth = newValue.width as number
              this.draw()
            })
            .onTouch((event: TouchEvent) => this.handleTouch(event))
            .onReady(() => this.draw())
        }
        .width('100%')
        .height(this.chartHeight)
      }
    }
  }

  @Builder
  EmptyView() {
    Column() {
      Text('暂无数据')
        .fontSize(14)
        .fontColor(this.labelColor)
    }
    .width('100%')
    .height(this.chartHeight)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#FAFAFA')
    .borderRadius(8)
  }

  // 绘制逻辑
  private draw() {
    if (this.data.length === 0 || this.canvasWidth === 0) return
    
    const width = this.canvasWidth
    const height = this.chartHeight
    const padding: ChartPadding = { top: 20, right: 20, bottom: 30, left: 50 }
    const chartW = width - padding.left - padding.right
    const chartH = height - padding.top - padding.bottom

    this.context.clearRect(0, 0, width, height)

    // 1. 计算极值
    let minVal = Math.min(...this.data)
    let maxVal = Math.max(...this.data)
    if (minVal === maxVal) {
      maxVal += 100
      minVal = Math.max(0, minVal - 100)
    } else {
      const range = maxVal - minVal
      maxVal += range * 0.1
      minVal = Math.max(0, minVal - range * 0.1)
    }

    // 2. 绘制网格和Y轴标签
    this.drawGridAndYLabels(width, height, padding, minVal, maxVal, chartH)

    // 3. 绘制数据线和填充
    const points = this.calculatePoints(chartW, chartH, padding, minVal, maxVal)
    this.drawDataLine(points, height, padding)

    // 4. 绘制X轴标签
    this.drawXLabels(points, height, padding)

    // 5. 绘制交互高亮
    this.drawHighlight(points, height, padding)
  }

  private drawGridAndYLabels(w: number, h: number, p: ChartPadding, min: number, max: number, ch: number) {
    this.context.lineWidth = 1
    this.context.fillStyle = this.labelColor
    this.context.font = '10vp sans-serif'
    this.context.textAlign = 'right'
    this.context.textBaseline = 'middle'

    // Y轴线
    this.context.strokeStyle = '#E4E7ED'
    this.context.beginPath()
    this.context.moveTo(p.left, p.top)
    this.context.lineTo(p.left, h - p.bottom)
    this.context.stroke()

    // 5条刻度线
    for (let i = 0; i <= 4; i++) {
      const val = min + (max - min) * (i / 4)
      const y = h - p.bottom - (ch * (i / 4))
      
      this.context.fillText(this.formatCompactNumber(val), p.left - 5, y)

      if (i > 0) { // 第一条线通常是X轴，单独画或包含在这里
        this.context.beginPath()
        this.context.strokeStyle = this.gridColor
        this.context.moveTo(p.left, y)
        this.context.lineTo(w - p.right, y)
        this.context.stroke()
      }
    }

    // X轴底线
    this.context.beginPath()
    this.context.strokeStyle = '#E4E7ED'
    this.context.moveTo(p.left, h - p.bottom)
    this.context.lineTo(w - p.right, h - p.bottom)
    this.context.stroke()
  }

  private calculatePoints(cw: number, ch: number, p: ChartPadding, min: number, max: number): number[][] {
    const count = this.data.length
    const stepX = count > 1 ? cw / (count - 1) : cw
    const points: number[][] = []

    for (let i = 0; i < count; i++) {
      const x = p.left + stepX * i
      const norm = (this.data[i] - min) / (max - min)
      const y = (p.top + ch) - ch * norm
      points.push([x, y])
    }
    return points
  }

  private drawDataLine(points: number[][], h: number, p: ChartPadding) {
    if (points.length === 0) return

    this.context.strokeStyle = this.lineColor
    this.context.lineWidth = 2
    this.context.beginPath()
    this.context.moveTo(points[0][0], points[0][1])
    for (let i = 1; i < points.length; i++) {
      this.context.lineTo(points[i][0], points[i][1])
    }
    this.context.stroke()

    // 渐变填充
    const gradient = this.context.createLinearGradient(0, p.top, 0, h - p.bottom)
    gradient.addColorStop(0, this.gradientStartColor)
    gradient.addColorStop(1, this.gradientEndColor)
    this.context.fillStyle = gradient
    
    this.context.beginPath()
    this.context.moveTo(points[0][0], points[0][1])
    for (let i = 1; i < points.length; i++) {
      this.context.lineTo(points[i][0], points[i][1])
    }
    this.context.lineTo(points[points.length - 1][0], h - p.bottom)
    this.context.lineTo(p.left, h - p.bottom)
    this.context.closePath()
    this.context.fill()
  }

  private drawXLabels(points: number[][], h: number, p: ChartPadding) {
    if (points.length === 0) return
    
    this.context.textAlign = 'center'
    this.context.textBaseline = 'top'
    this.context.fillStyle = this.labelColor

    const count = points.length
    // 只显示首、中、尾三个标签，防止重叠
    const indices = [0, Math.floor((count - 1) / 2), count - 1]
    const uniqueIndices = Array.from(new Set(indices))

    uniqueIndices.forEach(idx => {
      if (idx >= 0 && idx < count) {
        const x = points[idx][0]
        const text = this.labels[idx] || ''
        this.context.fillText(text, x, h - p.bottom + 5)
      }
    })
  }

  private drawHighlight(points: number[][], h: number, p: ChartPadding) {
    if (this.highlightIndex < 0 || this.highlightIndex >= points.length) return

    const idx = this.highlightIndex
    const pt = points[idx]
    const val = this.data[idx]
    const label = this.labels[idx]

    // 垂直虚线
    this.context.beginPath()
    this.context.strokeStyle = '#909399'
    this.context.lineWidth = 1
    this.context.setLineDash([4, 4])
    this.context.moveTo(pt[0], p.top)
    this.context.lineTo(pt[0], h - p.bottom)
    this.context.stroke()
    this.context.setLineDash([])

    // 数据点
    this.context.beginPath()
    this.context.fillStyle = '#FFFFFF'
    this.context.strokeStyle = this.lineColor
    this.context.lineWidth = 2
    this.context.arc(pt[0], pt[1], 4, 0, Math.PI * 2)
    this.context.fill()
    this.context.stroke()

    // Tooltip
    this.drawTooltip(pt[0], pt[1], `${label}\n${val.toFixed(2)}`, this.canvasWidth, p.top)
  }

  private drawTooltip(x: number, y: number, text: string, maxWidth: number, topLimit: number) {
    this.context.font = '12vp sans-serif'
    const lines = text.split('\n')
    let maxW = 0
    lines.forEach(l => {
      const m = this.context.measureText(l)
      if (m.width > maxW) maxW = m.width
    })
    const padding = 8
    const boxW = maxW + padding * 2
    const boxH = lines.length * 16 + padding * 2
    
    let boxX = x + 10
    let boxY = y - boxH / 2
    
    // 边界检查
    if (boxX + boxW > maxWidth) {
      boxX = x - 10 - boxW
    }
    if (boxY < topLimit) {
      boxY = topLimit
    }
    
    // 背景
    this.context.fillStyle = 'rgba(50, 50, 50, 0.8)'
    this.context.fillRect(boxX, boxY, boxW, boxH)
    
    // 文字
    this.context.fillStyle = '#FFFFFF'
    this.context.textAlign = 'left'
    this.context.textBaseline = 'top'
    for(let i=0; i<lines.length; i++) {
      this.context.fillText(lines[i], boxX + padding, boxY + padding + i * 16)
    }
  }

  private handleTouch(event: TouchEvent) {
    if (this.data.length === 0) return
    
    if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      this.highlightIndex = -1
      this.draw()
      return
    }

    const touchX = event.touches[0].x
    const paddingLeft = 50
    const paddingRight = 20
    const chartW = this.canvasWidth - paddingLeft - paddingRight
    const count = this.data.length
    const stepX = count > 1 ? chartW / (count - 1) : chartW

    let idx = Math.round((touchX - paddingLeft) / stepX)
    if (idx < 0) idx = 0
    if (idx >= count) idx = count - 1

    if (this.highlightIndex !== idx) {
      this.highlightIndex = idx
      this.draw()
    }
  }

  private formatCompactNumber(n: number): string {
    if (n >= 10000) {
      return (n / 10000).toFixed(1) + 'w'
    }
    return n.toFixed(0)
  }
}
