import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { getRawFileImageDataurl, saveImageDataurl, savePdf } from '../common/File'
import { yjRequestStream } from '../common/Request'

interface AnswerImage {
  image: ImageItem[]
}

interface ImageItem {
  questionName?: string,
  answerImage: string,
  trace: TraceItem[]
}

interface TraceItem {
  type: string,
  coord: number[],
  content: string,
  position: string,
  size: number,
  color: string
}

@ComponentV2
export default struct Answerimage {
  @Param scorereportId: string = ''
  @Param studentAccount: string = ''
  @Param name: string = ''
  @Local resultImage: string[] = []
  @Local questionNames: string[] = []
  context = this.getUIContext().getHostContext() as common.UIAbilityContext
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  build() {
    List() {
      if (this.resultImage.length === 0) {
        ListItem() {
          Image($r('app.media.noimage'))
            .layoutWeight(1)
        }
      }
      if (this.resultImage.length > 0) {
        ListItem() {
          Button('导出')
            .width('100%')
            .onClick(async () => {
              await savePdf(this.context, this.resultImage, this.name)
            })
        }
        .margin({
          bottom: $r('sys.float.ohos_id_elements_margin_vertical_m')
        })
      }
      ForEach(this.resultImage, (item: string, index) => {
        ListItem() {
          Row() {
            if (this.questionNames[index]) {
              Text(this.questionNames[index])
                .enableAutoSpacing(true)
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
            }
            if (!item) {
              Image($r('app.media.noimage'))
                .layoutWeight(1)
            }
            if (item) {
              Image(item)
                .layoutWeight(1)
                .onClick(async () => {
                  await saveImageDataurl(this.context, item)
                })
            }
          }
        }
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
        })
      })
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
    .onAppear(async () => {
      this.dialogControllerProgress.open()
      const res = await yjRequestStream(this.context, '/getStudentAnswerImage', {
        id: this.scorereportId,
        studentAccount: this.studentAccount
      })
      this.dialogControllerProgress.close()
      if (res !== 'fail') {
        const answerImage = JSON.parse(res).data as AnswerImage
        for (let i = 0; i < answerImage.image.length; i++) {
          const imageItem = answerImage.image[i]
          if (imageItem.questionName) {
            this.questionNames.push(imageItem.questionName)
          }
          if (!imageItem.answerImage) {
            const dataurl = getRawFileImageDataurl(this.context, 'noimage.png')
            this.resultImage.push(dataurl)
          }
          if (imageItem.answerImage) {
            this.resultImage.push(imageItem.answerImage)
          }
        }
      }
    })
  }
}