import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { yjRequest } from '../common/Request'

interface MarkProgress {
  progress: number | false,
  finished: number,
  total: number,
  list: Item[]
}

interface Item {
  questionName: string,
  progress: number,
  finished: number,
  total: number
}

@ComponentV2
export default struct Markprogress {
  @Param examId: string = ''
  @Param subjectName: string = ''
  @Local markProgress: MarkProgress | undefined = undefined
  context = this.getUIContext().getHostContext() as common.UIAbilityContext
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  build() {
    List() {
      if (this.markProgress) {
        if (this.markProgress.progress !== false) {
          ListItem() {
            Row() {
              Text('整体')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Progress({
                value: this.markProgress.progress
              })
                .layoutWeight(1)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(this.markProgress.progress + '%')
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(this.markProgress.finished + '/' + this.markProgress.total)
            }
          }
        }
        ListItem() {
          Text('小题')
            .fontWeight(FontWeight.Medium)
        }
        .margin({
          top: this.markProgress.progress === false ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
        })

        ForEach(this.markProgress.list, (item: Item) => {
          ListItem() {
            Row() {
              Text(item.questionName)
                .enableAutoSpacing(true)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Progress({
                value: item.progress
              })
                .layoutWeight(1)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(item.progress + '%')
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(item.finished + '/' + item.total)
            }
          }
          .margin({
            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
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
      const res = await yjRequest(this.context, '/getMarkProgress', {
        id: this.examId,
        subject: this.subjectName
      })
      this.dialogControllerProgress.close()
      if (res !== 'fail') {
        this.markProgress = JSON.parse(res).data as MarkProgress
      }
    })
  }
}