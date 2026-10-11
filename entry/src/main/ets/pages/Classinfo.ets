import { common } from '@kit.AbilityKit'
import { LoadingDialog, promptAction } from '@kit.ArkUI'
import { yjRequest } from '../common/Request'
import { ClassItem, ClassSubjectItem } from './Class'

@ComponentV2
export default struct Classinfo {
  @Param info: ClassItem | undefined = undefined

  build() {
    List() {
      if (this.info) {
        ListItem() {
          Text() {
            Span('ID：')
              .fontWeight(FontWeight.Medium)
            Span(this.info.classId)
          }
        }

        ListItem() {
          Text() {
            Span('名称：')
              .fontWeight(FontWeight.Medium)
            Span(this.info.name)
          }
          .enableAutoSpacing(true)
        }
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_l')
        })

        ListItem() {
          Text('老师')
            .fontWeight(FontWeight.Medium)
        }
        .margin({
          bottom: $r('sys.float.ohos_id_elements_margin_vertical_m'),
          top: $r('sys.float.ohos_id_elements_margin_vertical_l')
        })

        ForEach(this.info.subject, (item: ClassSubjectItem) => {
          ListItem() {
            Text(item.name + '：' + item.teacher.join('、'))
              .enableAutoSpacing(true)
          }
          .margin({
            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
        })
        ListItem() {
          Text() {
            Span('学生：')
              .fontWeight(FontWeight.Medium)
            Span(this.info.student.join('、'))
          }
        }
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_l')
        })
      }
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
  }
}