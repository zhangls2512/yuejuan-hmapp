import { common } from '@kit.AbilityKit'
import { LoadingDialog, promptAction } from '@kit.ArkUI'
import { yjRequest } from '../common/Request'

@ComponentV2
export default struct Newaccount {
  @Consumer() isShowNewSheet: boolean = false
  @Param type: string = ''
  @Local name: string = ''
  context = this.getUIContext().getHostContext() as common.UIAbilityContext
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  build() {
    List() {
      ListItem() {
        Column() {
          TextInput({
            placeholder: '请输入姓名',
            text: this.name!!
          })
            .defaultFocus(true)
            .enableAutoSpacing(true)
          Button('新增')
            .enabled(this.name.length > 0)
            .margin({
              top: $r('sys.float.ohos_id_elements_margin_vertical_l')
            })
            .width('100%')
            .onClick(async () => {
              this.dialogControllerProgress.open()
              const res = await yjRequest(this.context, '/newAccount', {
                type: this.type,
                name: this.name
              })
              this.dialogControllerProgress.close()
              if (res !== 'fail') {
                await promptAction.openToast({
                  message: '新增成功'
                })
                this.isShowNewSheet = false
                this.context.eventHub.emit('refreshAccount')
              }
            })
        }
      }
      .margin({
        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
      })
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
  }
}