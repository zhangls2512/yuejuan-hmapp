import { common } from '@kit.AbilityKit'
import { LoadingDialog, promptAction } from '@kit.ArkUI'
import { removeAccount } from '../common/Account'
import { yjRequest } from '../common/Request'

@ComponentV2
export default struct Updatepassword {
  @Consumer() isShowUpdatepasswordSheet: boolean = false
  @Local password: string = ''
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
            placeholder: '请输入密码',
            text: this.password!!
          })
            .contentType(ContentType.PASSWORD)
            .defaultFocus(true)
            .enableAutoSpacing(true)
            .maxLength(32)
            .type(InputType.Password)
          Button('修改')
            .enabled(this.password.length >= 8)
            .margin({
              top: $r('sys.float.ohos_id_elements_margin_vertical_l')
            })
            .width('100%')
            .onClick(async () => {
              this.dialogControllerProgress.open()
              const res = await yjRequest(this.context, '/updateAccountPassword', {
                password: this.password
              })
              this.dialogControllerProgress.close()
              if (res !== 'fail') {
                await promptAction.openToast({
                  message: '修改成功，请重新登录'
                })
                await removeAccount()
                this.isShowUpdatepasswordSheet = false
                this.context.eventHub.emit('refreshIndex')
                this.context.eventHub.emit('refreshMe')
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