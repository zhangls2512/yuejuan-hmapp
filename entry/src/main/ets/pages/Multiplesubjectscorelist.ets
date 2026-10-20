import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { yjRequest } from '../common/Request'
import { TeacherStudentItem } from './Scorereport'

@ComponentV2
export default struct Multiplesubjectscorelist {
  @Param scorereportId: string = ''
  @Param student: TeacherStudentItem[] = []
  @Local studentMap: Record<string, string> = {}
  context = this.getUIContext().getHostContext() as common.UIAbilityContext
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  build() {
    List() {
      if (this.student.length === 0) {
        ListItem() {
          Text('无数据')
        }
        .width('100%')
      }
      ForEach(this.student, (item: TeacherStudentItem, index) => {
        ListItem() {
          Column() {
            Text(this.studentMap[item.account])
              .enableAutoSpacing(true)
              .fontSize($r('sys.float.ohos_id_text_size_dialog_tittle'))
              .fontWeight(FontWeight.Bold)
            ForEach(item.subject, (subjectItem: TeacherStudentItem) => {
              Divider()
                .margin({
                  top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                })
              Row() {
                Text('【' + subjectItem.name + '】')
                  .enableAutoSpacing(true)
                  .fontWeight(FontWeight.Medium)
                  .width('35%')
                Blank()
                  .width('5%')
                Column() {
                  Text() {
                    Span('分数（含附加题）：')
                      .fontWeight(FontWeight.Medium)
                    Span(String(subjectItem.totalScoreWithExtra))
                  }

                  Text() {
                    Span('分数（不含附加题）：')
                      .fontWeight(FontWeight.Medium)
                    Span(String(subjectItem.totalScoreWithoutExtra))
                  }
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  Text() {
                    Span('附加题分数：')
                      .fontWeight(FontWeight.Medium)
                    Span(String(subjectItem.extraTotalScore))
                  }
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  if (subjectItem.fuScore !== undefined) {
                    Text() {
                      Span('赋分：')
                        .fontWeight(FontWeight.Medium)
                      Span(String(subjectItem.fuScore))
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                  }
                  if (subjectItem.level !== undefined) {
                    Text() {
                      Span('等级：')
                        .fontWeight(FontWeight.Medium)
                      Span(subjectItem.level)
                    }
                    .enableAutoSpacing(true)
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                  }
                  Text() {
                    Span('联次：')
                      .fontWeight(FontWeight.Medium)
                    Span(String(subjectItem.jointRank))
                  }
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  if (subjectItem.schoolRank !== undefined) {
                    Text() {
                      Span('校次：')
                        .fontWeight(FontWeight.Medium)
                      Span(String(subjectItem.schoolRank))
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                  }
                  if (subjectItem.classRank !== undefined) {
                    Text() {
                      Span('班次：')
                        .fontWeight(FontWeight.Medium)
                      Span(String(subjectItem.classRank))
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .width('60%')
              }
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })
            })
            Divider()
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })
          }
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
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
    .onAppear(async () => {
      this.dialogControllerProgress.open()
      const res = await yjRequest(this.context, '/getScorereportStudentMap', {
        id: this.scorereportId
      })
      this.dialogControllerProgress.close()
      if (res !== 'fail') {
        this.studentMap = JSON.parse(res).data as Record<string, string>
      }
    })
  }
}