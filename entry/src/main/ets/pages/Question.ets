import { common } from '@kit.AbilityKit'
import { LoadingDialog, promptAction } from '@kit.ArkUI'
import { read, write } from '../common/File'
import copy from '../common/Pasteboard'
import { getPreferType } from '../common/Prefertype'
import { yjRequest, yjRequestStream } from '../common/Request'
import Previewimage from './Previewimage'

interface QuestionItem {
  questionId: string,
  question: string,
  answer: string,
  type: string,
  difficulty: number,
  subject: string,
  knowledgepoint: string[]
}

@ComponentV2
export default struct Question {
  @Local isShowImageSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local questionArray: QuestionItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  image = ''
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  @Builder
  ImageSheetBuilder() {
    Previewimage({
      image: this.image
    })
  }

  build() {
    Refresh({
      refreshing: $$this.loading
    }) {
      List() {
        if (this.questionArray.length === 0 && !this.loading) {
          ListItem() {
            Text('无数据')
          }
          .width('100%')
        }
        ForEach(this.questionArray, (item: QuestionItem, index) => {
          ListItem() {
            Column() {
              Row() {
                Text('ID')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(item.questionId)
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)
              .stateStyles({
                normal: {
                  .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                },
                hovered: {
                  .backgroundColor($r('sys.color.interactive_hover'))
                },
                pressed: {
                  .backgroundColor($r('sys.color.interactive_pressed'))
                }
              })
              .onClick(async () => {
                await copy(this.context, this.UIContext, item.questionId)
              })

              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('题目')
                  .fontWeight(FontWeight.Medium)
                  .layoutWeight(1)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Image($r('app.media.right'))
                  .fillColor($r('sys.color.icon_fourth'))
                  .height(12)
                  .width(12)
              }
              .borderRadius(12)
              .padding(12)
              .stateStyles({
                normal: {
                  .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                },
                hovered: {
                  .backgroundColor($r('sys.color.interactive_hover'))
                },
                pressed: {
                  .backgroundColor($r('sys.color.interactive_pressed'))
                }
              })
              .onClick(async () => {
                const res = await read(this.context.tempDir + '/questionimage/' + item.questionId + '-question.txt')
                if (res !== 'fail') {
                  this.image = res
                  this.isShowImageSheet = true
                }
                if (res === 'fail') {
                  await promptAction.openToast({
                    message: '图片不存在'
                  })
                }
              })

              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('答案')
                  .fontWeight(FontWeight.Medium)
                  .layoutWeight(1)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Image($r('app.media.right'))
                  .fillColor($r('sys.color.icon_fourth'))
                  .height(12)
                  .width(12)
              }
              .borderRadius(12)
              .padding(12)
              .stateStyles({
                normal: {
                  .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                },
                hovered: {
                  .backgroundColor($r('sys.color.interactive_hover'))
                },
                pressed: {
                  .backgroundColor($r('sys.color.interactive_pressed'))
                }
              })
              .onClick(async () => {
                const res = await read(this.context.tempDir + '/questionimage/' + item.questionId + '-answer.txt')
                if (res !== 'fail') {
                  this.image = res
                  this.isShowImageSheet = true
                }
                if (res === 'fail') {
                  await promptAction.openToast({
                    message: '图片不存在'
                  })
                }
              })

              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('类型')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(item.type)
                  .enableAutoSpacing(true)
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)

              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('难度')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(String(item.difficulty))
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)

              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('科目')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(item.subject)
                  .enableAutoSpacing(true)
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)

              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('知识点')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(item.knowledgepoint.join('、'))
                  .enableAutoSpacing(true)
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)

              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('删除')
                  .fontColor($r('sys.color.warning'))
                  .fontWeight(FontWeight.Medium)
                  .layoutWeight(1)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Image($r('app.media.right'))
                  .fillColor($r('sys.color.icon_fourth'))
                  .height(12)
                  .width(12)
              }
              .borderRadius(12)
              .padding(12)
              .stateStyles({
                normal: {
                  .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                },
                hovered: {
                  .backgroundColor($r('sys.color.interactive_hover'))
                },
                pressed: {
                  .backgroundColor($r('sys.color.interactive_pressed'))
                }
              })
              .onClick(async () => {
                const promptAction = this.UIContext.getPromptAction()
                const data = await promptAction.showDialog({
                  title: '提示',
                  message: '删除成功后无法恢复，确定删除？',
                  buttons: [
                    {
                      text: '取消',
                      color: $r('sys.color.font_primary')
                    },
                    {
                      text: '删除',
                      color: $r('sys.color.warning')
                    }
                  ]
                })
                if (data.index === 1) {
                  this.dialogControllerProgress.open()
                  const res = await yjRequest(this.context, '/deleteQuestion', {
                    id: item.questionId
                  })
                  this.dialogControllerProgress.close()
                  if (res !== 'fail') {
                    await promptAction.openToast({
                      message: '删除成功'
                    })
                    this.loading = true
                  }
                }
              })
            }
            .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
            .borderRadius($r('sys.float.ohos_id_corner_radius_default_l'))
            .padding($r('sys.float.ohos_id_corner_radius_mark'))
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
        if (this.questionArray.length > 0 && this.lastCount === 10) {
          this.endLoading = true
          const res = await yjRequestStream(this.context, '/getQuestionList', {
            scope: 'all',
            skip: this.questionArray.length,
            limit: 10
          })
          this.endLoading = false
          if (res !== 'fail') {
            const questionArray = JSON.parse(res).data as QuestionItem[]
            const dir = this.context.tempDir + '/questionimage/'
            for (let i = 0; i < questionArray.length; i++) {
              const item = questionArray[i]
              await write(dir + item.questionId + '-question.txt', item.question)
              await write(dir + item.questionId + '-answer.txt', item.answer)
              item.question = ''
              item.answer = ''
              this.questionArray.push(item)
            }
            this.lastCount = questionArray.length
          }
        }
      })
    }
    .keyboardShortcut('R', [ModifierKey.CTRL], () => {
      this.loading = true
    })
    .onRefreshing(async () => {
      this.questionArray = []
      this.lastCount = -1
      const res = await yjRequestStream(this.context, '/getQuestionList', {
        scope: 'all',
        skip: 0,
        limit: 10
      })
      if (res !== 'fail') {
        const questionArray = JSON.parse(res).data as QuestionItem[]
        const dir = this.context.tempDir + '/questionimage/'
        for (let i = 0; i < questionArray.length; i++) {
          const item = questionArray[i]
          await write(dir + item.questionId + '-question.txt', item.question)
          await write(dir + item.questionId + '-answer.txt', item.answer)
          item.question = ''
          item.answer = ''
          this.questionArray.push(item)
        }
        this.lastCount = this.questionArray.length
      }
      this.loading = false
    })
    .padding({
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      top: this.preferType === SheetType.BOTTOM ? 0 : $r('sys.float.ohos_id_default_padding_top')
    })
    .onAppear(() => {
      this.preferType = getPreferType(this.UIContext)
      this.context.eventHub.on('refreshQuestion', () => {
        this.loading = true
      })
      this.loading = true
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshQuestion')
    })
    .bindSheet(this.isShowImageSheet!!, this.ImageSheetBuilder(), {
      height: SheetSize.FIT_CONTENT,
      preferType: this.preferType,
      title: {
        title: '图片预览'
      },
      onDisappear: () => {
        this.image = ''
      }
    })
  }
}