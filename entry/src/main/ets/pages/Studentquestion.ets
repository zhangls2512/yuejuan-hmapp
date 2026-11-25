import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import Questionandanswer from './Questionandanswer'
import Questionanswer from './Questionanswer'
import { StudentQuestionItem } from './Scorereport'

@ComponentV2
export default struct Studentquestion {
  @Provider() isShowQuestionandanswerSheet: boolean = false
  @Param scorereportId: string = ''
  @Param studentAccount: string = ''
  @Local isShowQuestionanswerSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local question: StudentQuestionItem[] = []
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  questionName = ''
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  @Builder
  QuestionanswerSheetBuilder() {
    Questionanswer({
      scorereportId: this.scorereportId,
      studentAccount: this.studentAccount,
      questionName: this.questionName
    })
  }

  @Builder
  QuestionandanswerSheetBuilder() {
    Questionandanswer({
      scorereportId: this.scorereportId,
      questionName: this.questionName
    })
  }

  build() {
    List() {
      if (this.question.length === 0) {
        ListItem() {
          Text('无数据')
        }
        .width('100%')
      }
      ForEach(this.question, (item: StudentQuestionItem, index) => {
        ListItem() {
          Column() {
            Row() {
              Text('题号')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(item.questionName)
                .enableAutoSpacing(true)
                .fontColor($r('sys.color.font_secondary'))
                .fontSize($r('sys.float.ohos_id_text_size_body2'))
                .layoutWeight(1)
                .textAlign(TextAlign.End)
            }
            .borderRadius(12)
            .padding(12)

            if (item.answer !== undefined) {
              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('作答')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(item.answer)
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)
            }
            if (item.answer === undefined) {
              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('作答')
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
              .onClick(() => {
                this.questionName = item.questionName
                this.isShowQuestionanswerSheet = true
              })
            }
            if (item.correctAnswer !== undefined) {
              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('答案')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(item.correctAnswer)
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)
            }
            Divider()
              .padding({
                left: 12,
                right: 12
              })
            Row() {
              Text('得分')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(String(item.score))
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
              Text('总分')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(String(item.totalScore))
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
            .onClick(() => {
              this.questionName = item.questionName
              this.isShowQuestionandanswerSheet = true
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
      ListItem()
        .bindSheet(this.isShowQuestionandanswerSheet!!, this.QuestionandanswerSheetBuilder(), {
          preferType: this.preferType,
          title: {
            title: '题目'
          },
          onDisappear: () => {
            this.questionName = ''
          }
        })
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
    .onAppear(async () => {
      this.preferType = getPreferType(this.UIContext)
      this.dialogControllerProgress.open()
      const res = await yjRequest(this.context, '/getStudentAnswerList', {
        id: this.scorereportId,
        studentAccount: this.studentAccount
      })
      this.dialogControllerProgress.close()
      if (res !== 'fail') {
        this.question = JSON.parse(res).data as StudentQuestionItem[]
      }
    })
    .bindSheet(this.isShowQuestionanswerSheet!!, this.QuestionanswerSheetBuilder(), {
      preferType: this.preferType,
      title: {
        title: '作答'
      },
      onDisappear: () => {
        this.questionName = ''
      }
    })
  }
}