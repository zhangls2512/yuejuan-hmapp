import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { saveImageDataurl } from '../common/File'
import { yjRequestStream } from '../common/Request'

interface QuestionAnswer {
  question: string,
  answer: string,
  difficulty: number,
  knowledgepoint: string[]
}

@ComponentV2
export default struct Questionandanswer {
  @Consumer() isShowQuestionandanswerSheet: boolean = false
  @Param scorereportId: string = ''
  @Param questionName: string = ''
  @Local questionAnswer: QuestionAnswer | undefined = undefined
  context = this.getUIContext().getHostContext() as common.UIAbilityContext
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  build() {
    List() {
      if (this.questionAnswer) {
        ListItem() {
          Row() {
            Text('题目')
              .fontWeight(FontWeight.Medium)
              .margin({
                right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
              })
            if (!this.questionAnswer.question) {
              Image($r('app.media.noimage'))
                .layoutWeight(1)
            }
            if (this.questionAnswer.question) {
              Image(this.questionAnswer.question)
                .layoutWeight(1)
                .onClick(async () => {
                  if (this.questionAnswer) {
                    await saveImageDataurl(this.context, this.questionAnswer.question)
                  }
                })
            }
          }
        }

        ListItem() {
          Row() {
            Text('答案')
              .fontWeight(FontWeight.Medium)
              .margin({
                right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
              })
            if (!this.questionAnswer.answer) {
              Image($r('app.media.noimage'))
                .layoutWeight(1)
            }
            if (this.questionAnswer.answer) {
              Image(this.questionAnswer.answer)
                .layoutWeight(1)
                .onClick(async () => {
                  if (this.questionAnswer) {
                    await saveImageDataurl(this.context, this.questionAnswer.answer)
                  }
                })
            }
          }
        }
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
        })

        ListItem() {
          Text() {
            Span('难度：')
              .fontWeight(FontWeight.Medium)
            Span(String(this.questionAnswer.difficulty))
          }
        }
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
        })

        ListItem() {
          Text() {
            Span('知识点：')
              .fontWeight(FontWeight.Medium)
            Span(this.questionAnswer.knowledgepoint.join('、'))
          }
        }
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
        })
      }
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
    .onAppear(async () => {
      this.dialogControllerProgress.open()
      const res = await yjRequestStream(this.context, '/getQuestionAndAnswer', {
        id: this.scorereportId,
        questionName: this.questionName
      })
      this.dialogControllerProgress.close()
      if (res !== 'fail') {
        this.questionAnswer = JSON.parse(res).data as QuestionAnswer
      }
      if (res === 'fail') {
        this.isShowQuestionandanswerSheet = false
      }
    })
  }
}