import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import Answerimage from './Answerimage'
import Knowledgepoint from './Knowledgepoint'
import { KnowledgepointItem, TeacherStudentItem } from './Scorereport'
import Studentquestion from './Studentquestion'

@ComponentV2
export default struct Scorelist {
  @Param scorereportId: string = ''
  @Param student: TeacherStudentItem[] = []
  @Param name: string = ''
  @Local isShowAnswerimageSheet: boolean = false
  @Local isShowStudentquestionSheet: boolean = false
  @Local isShowKnowledgepointSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local studentMap: Record<string, string> = {}
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  studentAccount = ''
  knowledgepoint: KnowledgepointItem[] = []
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  @Builder
  AnswerimageSheetBuilder() {
    Answerimage({
      scorereportId: this.scorereportId,
      studentAccount: this.studentAccount,
      name: this.name
    })
  }

  @Builder
  StudentquestionSheetBuilder() {
    Studentquestion({
      scorereportId: this.scorereportId,
      studentAccount: this.studentAccount
    })
  }

  @Builder
  KnowledgepointSheetBuilder() {
    Knowledgepoint({
      knowledgepoint: this.knowledgepoint
    })
  }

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
            Row() {
              Text('序号')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(String(index + 1))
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
              Text('姓名')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(this.studentMap[item.account])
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
              Text('分数（含附加题）')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(String(item.totalScoreWithExtra))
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
              Text('分数（不含附加题）')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(String(item.totalScoreWithoutExtra))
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
              Text('附加题分数')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(String(item.extraTotalScore))
                .fontColor($r('sys.color.font_secondary'))
                .fontSize($r('sys.float.ohos_id_text_size_body2'))
                .layoutWeight(1)
                .textAlign(TextAlign.End)
            }
            .borderRadius(12)
            .padding(12)

            if (item.fuScore !== undefined) {
              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('赋分')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(String(item.fuScore))
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)
            }
            if (item.level !== undefined) {
              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('等级')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(item.level)
                  .enableAutoSpacing(true)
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
              Text('联次')
                .fontWeight(FontWeight.Medium)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Text(String(item.jointRank))
                .fontColor($r('sys.color.font_secondary'))
                .fontSize($r('sys.float.ohos_id_text_size_body2'))
                .layoutWeight(1)
                .textAlign(TextAlign.End)
            }
            .borderRadius(12)
            .padding(12)

            if (item.schoolRank !== undefined) {
              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('校次')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(String(item.schoolRank))
                  .fontColor($r('sys.color.font_secondary'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
              .borderRadius(12)
              .padding(12)
            }
            if (item.classRank !== undefined) {
              Divider()
                .padding({
                  left: 12,
                  right: 12
                })
              Row() {
                Text('班次')
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                  })
                Text(String(item.classRank))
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
              Text('原卷')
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
              this.studentAccount = item.account
              this.isShowAnswerimageSheet = true
            })

            Divider()
              .padding({
                left: 12,
                right: 12
              })
            Row() {
              Text('小题作答情况')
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
              this.studentAccount = item.account
              this.isShowStudentquestionSheet = true
            })

            Divider()
              .padding({
                left: 12,
                right: 12
              })
            Row() {
              Text('知识点掌握情况')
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
              this.dialogControllerProgress.open()
              const res = await yjRequest(this.context, '/getStudentKnowledgepointList', {
                id: this.scorereportId,
                studentAccount: item.account
              })
              this.dialogControllerProgress.close()
              if (res !== 'fail') {
                this.knowledgepoint = JSON.parse(res).data as KnowledgepointItem[]
                this.isShowKnowledgepointSheet = true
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
      ListItem()
        .bindSheet(this.isShowAnswerimageSheet!!, this.AnswerimageSheetBuilder(), {
          preferType: this.preferType,
          title: {
            title: '原卷'
          },
          onDisappear: () => {
            this.studentAccount = ''
          }
        })
      ListItem()
        .bindSheet(this.isShowStudentquestionSheet!!, this.StudentquestionSheetBuilder(), {
          preferType: this.preferType,
          title: {
            title: '小题作答情况'
          },
          onDisappear: () => {
            this.studentAccount = ''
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
      const res = await yjRequest(this.context, '/getScorereportStudentMap', {
        id: this.scorereportId
      })
      this.dialogControllerProgress.close()
      if (res !== 'fail') {
        this.studentMap = JSON.parse(res).data as Record<string, string>
      }
    })
    .bindSheet(this.isShowKnowledgepointSheet!!, this.KnowledgepointSheetBuilder(), {
      preferType: this.preferType,
      title: {
        title: '知识点掌握情况'
      },
      onDisappear: () => {
        this.studentAccount = ''
        this.knowledgepoint = []
      }
    })
  }
}