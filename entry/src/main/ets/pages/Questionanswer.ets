import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { saveImageDataurl } from '../common/File'
import { yjRequestStream } from '../common/Request'

interface QuestionAnswer {
  answerImage: string[],
  stepScore: number[],
  totalScore: number
}

@ComponentV2
export default struct Questionanswer {
  @Param scorereportId: string = ''
  @Param studentAccount: string = ''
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
          Text() {
            Span('得分：')
              .fontWeight(FontWeight.Medium)
            Span(String(this.questionAnswer.totalScore))
          }
        }

        if (this.questionAnswer.stepScore.length > 1) {
          ForEach(this.questionAnswer.stepScore, (item: number, index) => {
            ListItem() {
              Text('步骤' + (index + 1) + '：' + item)
                .enableAutoSpacing(true)
            }
            .margin({
              top: $r('sys.float.ohos_id_elements_margin_vertical_m')
            })
          })
        }
        ForEach(this.questionAnswer.answerImage, (item: string, index) => {
          if (!item) {
            ListItem() {
              Image($r('app.media.noimage'))
            }
            .margin({
              top: index === 0 ? $r('sys.float.ohos_id_elements_margin_vertical_m') : 0
            })
          }
          if (item) {
            ListItem() {
              Image(item)
                .onClick(async () => {
                  await saveImageDataurl(this.context, item)
                })
            }
            .margin({
              top: index === 0 ? $r('sys.float.ohos_id_elements_margin_vertical_m') : 0
            })
          }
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
      const res = await yjRequestStream(this.context, '/getStudentQuestionAnswer', {
        id: this.scorereportId,
        studentAccount: this.studentAccount,
        questionName: this.questionName
      })
      this.dialogControllerProgress.close()
      if (res !== 'fail') {
        this.questionAnswer = JSON.parse(res).data as QuestionAnswer
      }
    })
  }
}