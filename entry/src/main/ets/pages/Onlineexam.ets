import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import { getTimeStringFromTimeStamp } from '../common/Stringformat'
import Answeronlineexam from './Answeronlineexam'

interface OnlineexamItem {
  examId: string,
  examName: string,
  examType: string,
  subject: string,
  startTime: number,
  endTime: number
}

@ComponentV2
export default struct Onlineexam {
  @Provider() isShowAnsweronlineexamSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local onlineexamArray: OnlineexamItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  @Local currentTime: number = -1
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  examId = ''
  subjectName = ''
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  @Builder
  AnsweronlineexamSheetBuilder() {
    Answeronlineexam({
      examId: this.examId,
      subjectName: this.subjectName
    })
  }

  build() {
    Refresh({
      refreshing: $$this.loading
    }) {
      List() {
        if (this.onlineexamArray.length === 0 && !this.loading) {
          ListItem() {
            Text('无数据')
          }
          .width('100%')
        }
        ForEach(this.onlineexamArray, (item: OnlineexamItem, index) => {
          ListItem() {
            Column() {
              Text(item.examName)
                .enableAutoSpacing(true)
                .fontSize($r('sys.float.ohos_id_text_size_dialog_tittle'))
                .fontWeight(FontWeight.Bold)
              Text() {
                Span('类型：')
                  .fontWeight(FontWeight.Medium)
                Span(item.examType)
              }
              .enableAutoSpacing(true)
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })

              Text() {
                Span('科目：')
                  .fontWeight(FontWeight.Medium)
                Span(item.subject)
              }
              .enableAutoSpacing(true)
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })

              Text() {
                Span('作答开始时间：')
                  .fontWeight(FontWeight.Medium)
                Span(getTimeStringFromTimeStamp(item.startTime))
              }
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })

              Text() {
                Span('作答结束时间：')
                  .fontWeight(FontWeight.Medium)
                Span(getTimeStringFromTimeStamp(item.endTime))
              }
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })

              Button('作答')
                .enabled(item.startTime <= this.currentTime)
                .margin({
                  top: $r('sys.float.ohos_id_elements_margin_vertical_l')
                })
                .width('100%')
                .onClick(() => {
                  this.examId = item.examId
                  this.subjectName = item.subject
                  this.isShowAnsweronlineexamSheet = true
                })
            }
            .alignItems(HorizontalAlign.Start)
            .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
            .borderColor($r('sys.color.font_primary'))
            .borderWidth(1)
            .borderRadius($r('sys.float.ohos_id_corner_radius_default_l'))
            .padding($r('sys.float.ohos_id_card_margin_middle'))
            .width('100%')
          }
          .margin({
            top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
        })
        if (this.endLoading) {
          ListItem() {
            LoadingProgress()
              .width('20%')
          }
          .margin({
            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
          .width('100%')
        }
        ListItem()
          .margin({
            bottom: 80
          })
      }
      .height('100%')
      .onReachEnd(async () => {
        if (this.onlineexamArray.length > 0 && this.lastCount === 10) {
          this.endLoading = true
          const res = await yjRequest(this.context, '/getOnlineExamList', {
            skip: this.onlineexamArray.length,
            limit: 10
          })
          this.endLoading = false
          if (res !== 'fail') {
            this.currentTime = Date.now()
            const onlineexamArray = JSON.parse(res).data as OnlineexamItem[]
            this.lastCount = onlineexamArray.length
            this.onlineexamArray = this.onlineexamArray.concat(onlineexamArray)
          }
        }
      })
    }
    .keyboardShortcut('R', [ModifierKey.CTRL], () => {
      this.loading = true
    })
    .padding({
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      top: this.preferType === SheetType.BOTTOM ? 0 : $r('sys.float.ohos_id_default_padding_top')
    })
    .onRefreshing(async () => {
      this.onlineexamArray = []
      this.lastCount = -1
      const res = await yjRequest(this.context, '/getOnlineExamList', {
        skip: 0,
        limit: 10
      })
      if (res !== 'fail') {
        this.currentTime = Date.now()
        this.onlineexamArray = JSON.parse(res).data as OnlineexamItem[]
        this.lastCount = this.onlineexamArray.length
      }
      this.loading = false
    })
    .onAppear(() => {
      this.preferType = getPreferType(this.UIContext)
      this.context.eventHub.on('refreshOnlineexam', () => {
        this.loading = true
      })
      this.loading = true
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshOnlineexam')
    })
    .bindSheet(this.isShowAnsweronlineexamSheet!!, this.AnsweronlineexamSheetBuilder(), {
      preferType: this.preferType,
      title: {
        title: '作答'
      },
      onDisappear: () => {
        this.examId = ''
        this.subjectName = ''
      },
      onWillDismiss: async (DismissSheetAction) => {
        const promptAction = this.UIContext.getPromptAction()
        const data = await promptAction.showDialog({
          title: '提示',
          message: '数据尚未保存，确定退出？',
          buttons: [
            {
              text: '取消',
              color: $r('sys.color.font_primary')
            },
            {
              text: '确定',
              color: $r('sys.color.font_emphasize')
            }
          ]
        })
        if (data.index === 1) {
          DismissSheetAction.dismiss()
        }
      }
    })
  }
}