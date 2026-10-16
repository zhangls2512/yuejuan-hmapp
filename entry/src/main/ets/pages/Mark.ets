import { common } from '@kit.AbilityKit'
import { LengthMetrics, LoadingDialog, promptAction, window } from '@kit.ArkUI'
import { deviceInfo } from '@kit.BasicServicesKit'
import { hdsEffect } from '@kit.UIDesignKit'
import { getTransparentImageDataurl } from '../common/File'
import { yjRequest, yjRequestStream } from '../common/Request'

interface Marktask {
  answerImage: string[],
  marklogList: MarklogItem[],
  consistencyCheck: boolean
}

interface MarklogItem {
  id: string,
  questionName: string,
  stepScore: number[][]
}

interface MarkItem {
  stepScore: number[],
  excellent: boolean,
  typicalMistake: boolean,
  doubtful: boolean
}

@ComponentV2
export default struct Mark {
  @Consumer() isShowMarkSheet: boolean = false
  @Param examId: string = ''
  @Param subjectName: string = ''
  @Param type: string = ''
  @Param markGroupNames: string[] = []
  @Local markGroupName: string = ''
  @Local finished: number = 0
  @Local quota: number = 0
  @Local huiping: boolean = false
  @Local answerImage: string[] = []
  @Local marklogList: MarklogItem[] = []
  @Local consistencyCheck: boolean = false
  @Local markList: MarkItem[] = []
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  async getMarkTask() {
    this.finished = 0
    this.quota = 0
    this.huiping = false
    this.answerImage = []
    this.marklogList = []
    this.markList = []
    this.consistencyCheck = false
    this.dialogControllerProgress.open()
    const finishedres = await yjRequest(this.context, '/getHistoryMarklogCount', {
      id: this.examId,
      subject: this.subjectName,
      name: this.markGroupName,
      type: this.type
    })
    this.dialogControllerProgress.close()
    if (finishedres !== 'fail') {
      this.finished = JSON.parse(finishedres).count as number
    }
    this.dialogControllerProgress.open()
    const quotares = await yjRequest(this.context, '/getMarkTaskQuota', {
      id: this.examId,
      subject: this.subjectName,
      name: this.markGroupName,
      type: this.type
    })
    this.dialogControllerProgress.close()
    if (quotares !== 'fail') {
      this.quota = JSON.parse(quotares).quota as number
    }
    this.dialogControllerProgress.open()
    const marktaskres = await yjRequestStream(this.context, '/getMarkTask', {
      id: this.examId,
      subject: this.subjectName,
      name: this.markGroupName,
      type: this.type
    })
    this.dialogControllerProgress.close()
    if (marktaskres !== 'fail') {
      const marktask = JSON.parse(marktaskres).data as Marktask
      this.answerImage = marktask.answerImage
      this.marklogList = marktask.marklogList
      this.markList = marktask.marklogList.map(item => {
        return {
          stepScore: item.stepScore.map(i => i[i.length - 1]),
          excellent: false,
          typicalMistake: false,
          doubtful: false
        } as MarkItem
      })
      this.consistencyCheck = marktask.consistencyCheck
    }
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Image($r('app.media.back'))
          }
          .bindTips('返回')
          .borderRadius(20)
          .height(40)
          .hitTestBehavior(HitTestMode.Block)
          .margin({
            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
          })
          .padding(11)
          .stateStyles({
            normal: {
              .backgroundColor($r('sys.color.interactive_hover'))
            },
            pressed: {
              .backgroundColor($r('sys.color.interactive_pressed'))
            }
          })
          .visualEffect(new hdsEffect.HdsEffectBuilder()
            .pointLight({
              sourceType: hdsEffect.PointLightSourceType.SOFT,
              illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER_CONTENT
            })
            .buildEffect())
          .width(40)
          .onClick(() => {
            this.isShowMarkSheet = false
          })

          Select(this.markGroupNames.map((item): SelectOption => {
            return {
              value: item
            }
          }))
            .margin({
              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
            })
            .selected(0)
            .value(this.markGroupName)
            .onSelect(async (index) => {
              this.markGroupName = this.markGroupNames[index]
              await this.getMarkTask()
            })
          Text() {
            Span('已阅量/任务量 ')
              .fontWeight(FontWeight.Medium)
            Span(this.finished + '/' + this.quota)
          }
          .enableAutoSpacing(true)
          .margin({
            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
          })

          Blank()
          if (this.huiping) {
            Text('继续阅卷')
              .fontColor($r('sys.color.font_emphasize'))
              .margin({
                right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
              })
              .onClick(async () => {
                await promptAction.openToast({
                  message: '待开发'
                })
              })
          }
          Text('阅卷记录')
            .fontColor($r('sys.color.font_emphasize'))
            .onClick(async () => {
              await promptAction.openToast({
                message: '待开发'
              })
            })
        }
        .width('100%')

        Row() {
          Column() {
            List() {
              ForEach(this.answerImage, (item: string) => {
                ListItem() {
                  Image(item)
                }
              })
            }
          }
          .width('60%')

          Blank()
            .width('5%')
          Column() {
            List() {
              ForEach(this.marklogList, (item: MarklogItem, index) => {
                ListItem() {
                  Column() {
                    Text(item.questionName)
                      .fontWeight(FontWeight.Medium)
                      .margin({
                        top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    ForEach(item.stepScore, (stepScoreItem: number[], stepScoreIndex) => {
                      Row() {
                        Text('步骤' + String(stepScoreIndex + 1))
                          .enableAutoSpacing(true)
                          .margin({
                            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                          })
                        Flex({
                          wrap: FlexWrap.Wrap,
                          space: {
                            main: LengthMetrics.vp(8),
                            cross: LengthMetrics.vp(8)
                          }
                        }) {
                          ForEach(stepScoreItem, (stepScore: number) => {
                            Row() {
                              Radio({
                                value: String(stepScore),
                                group: item.id + stepScoreIndex
                              })
                                .margin({
                                  right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                                })
                                .onChange(selected => {
                                  if (selected) {
                                    this.markList[index].stepScore[stepScoreIndex] = stepScore
                                  }
                                })
                              Text(String(stepScore))
                            }
                          })
                        }
                        .layoutWeight(1)
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    })
                    Row() {
                      Text('优秀')
                        .margin({
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                        })
                      Toggle({
                        type: ToggleType.Switch,
                        isOn: this.markList[index].excellent!!
                      })
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Row() {
                      Text('错误')
                        .margin({
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                        })
                      Toggle({
                        type: ToggleType.Switch,
                        isOn: this.markList[index].typicalMistake!!
                      })
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Row() {
                      Text('存疑')
                        .margin({
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                        })
                      Toggle({
                        type: ToggleType.Switch,
                        isOn: this.markList[index].doubtful!!
                      })
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                  }
                  .alignItems(HorizontalAlign.Start)
                }
                .margin({
                  top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
                })

                ListItem() {
                  Row() {
                    Button('提交')
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                      })
                      .onClick(async () => {
                        const traceImage: string[] = []
                        for (let i = 0; i < this.answerImage.length; i++) {
                          const item = this.answerImage[i]
                          const image = await getTransparentImageDataurl(item)
                          traceImage.push(image)
                        }
                        for (let i = 0; i < this.markList.length; i++) {
                          const item = this.markList[i]
                          this.dialogControllerProgress.open()
                          const res = await yjRequest(this.context, '/submitMarkTask', {
                            id: this.marklogList[i].id,
                            stepScore: item.stepScore,
                            traceImage: traceImage,
                            excellent: item.excellent,
                            typicalMistake: item.typicalMistake,
                            doubtful: item.doubtful,
                            consistencyCheck: this.consistencyCheck
                          })
                          this.dialogControllerProgress.close()
                          if (res !== 'fail') {
                            await this.getMarkTask()
                          }
                          if (res === 'fail') {
                            return
                          }
                        }
                      })
                    Button('提交问题卷')
                      .role(ButtonRole.ERROR)
                      .onClick(async () => {
                        const promptAction = this.UIContext.getPromptAction()
                        const data = await promptAction.showDialog({
                          title: '提示',
                          message: '提交成功后，该作答交由考试管理员或科组长或题组长处理。确定提交？',
                          buttons: [
                            {
                              text: '取消',
                              color: $r('sys.color.font_primary')
                            },
                            {
                              text: '确定',
                              color: $r('sys.color.font_emphasize')
                            }
                          ]
                        })
                        if (data.index === 1) {
                          for (let i = 0; i < this.marklogList.length; i++) {
                            const item = this.marklogList[i]
                            this.dialogControllerProgress.open()
                            const res = await yjRequest(this.context, '/newQuestionMarklog', {
                              id: item.id,
                              reason: '其他'
                            })
                            this.dialogControllerProgress.close()
                            if (res !== 'fail') {
                              await promptAction.openToast({
                                message: '提交成功'
                              })
                              await this.getMarkTask()
                            }
                            if (res === 'fail') {
                              return
                            }
                          }
                        }
                      })
                  }
                }
                .margin({
                  top: $r('sys.float.ohos_id_elements_margin_vertical_l')
                })
              })
            }
          }
          .width('35%')
        }
        .layoutWeight(1)
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_l')
        })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .height('100%')
    .padding($r('sys.float.ohos_id_elements_margin_vertical_l'))
    .onAppear(async () => {
      const lastWindow = await window.getLastWindow(this.context)
      lastWindow.setWindowDecorVisible(false)
      if (deviceInfo.deviceType === '2in1') {
        lastWindow.setWindowTitleButtonVisible(false, false, false)
      }
      await lastWindow.setSpecificSystemBarEnabled('status', false, true)
      await lastWindow.setPreferredOrientation(window.Orientation.LANDSCAPE)
      this.markGroupName = this.markGroupNames[0]
      await this.getMarkTask()
    })
    .onDisAppear(async () => {
      const lastWindow = await window.getLastWindow(this.context)
      await lastWindow.setPreferredOrientation(window.Orientation.PORTRAIT)
      await lastWindow.setSpecificSystemBarEnabled('status', true, true)
      if (deviceInfo.deviceType === '2in1') {
        lastWindow.setWindowTitleButtonVisible(true, true, true)
      }
      lastWindow.setWindowDecorVisible(true)
    })
  }
}