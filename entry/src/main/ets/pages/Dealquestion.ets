import { common } from '@kit.AbilityKit'
import { LengthMetrics, LoadingDialog, promptAction, uiMaterial, window } from '@kit.ArkUI'
import { deviceInfo } from '@kit.BasicServicesKit'
import { hdsEffect } from '@kit.UIDesignKit'
import { getTransparentImageDataurl, saveImageDataurl } from '../common/File'
import { yjRequest, yjRequestStream } from '../common/Request'

interface QuestionMarklogItem {
  id: string,
  questionName: string,
  questionReason: string,
  studentAccount: string,
  marked: boolean
}

interface MarkItem {
  stepScore: number[],
  excellent: boolean,
  typicalMistake: boolean
}

interface QuestionMarklogInfo {
  answerImage: string[],
  traceImage: string[],
  questionReason: string,
  questionNewAccount: string,
  studentAccount: string,
  marklogList: MarklogListItem[]
}

interface MarklogListItem {
  id: string,
  questionName: string,
  stepScore: number[][],
  markStepScore: number[],
  excellent: boolean,
  typicalMistake: boolean
}

@ComponentV2
export default struct Dealquestion {
  @Consumer() isShowDealquestionSheet: boolean = false
  @Param examId: string = ''
  @Param subjectName: string = ''
  @Local showQuestionMarklogList: boolean = false
  @Local answerImage: string[] = []
  @Local traceImage: string[] = []
  @Local marklogList: MarklogListItem[] = []
  @Local markList: MarkItem[] = []
  @Local questionReason: string = ''
  @Local questionNewAccount: string = ''
  @Local studentAccount: string = ''
  @Local questionMarklogList: QuestionMarklogItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  clear() {
    this.answerImage = []
    this.traceImage = []
    this.marklogList = []
    this.markList = []
    this.questionReason = ''
    this.questionNewAccount = ''
    this.studentAccount = ''
  }

  @Builder
  QuestionMarklogBuilder() {
    Scroll() {
      Column() {
        Row() {
          Text('题号')
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center)
            .width('30%')
          Blank()
            .width('5%')
          Text('处理')
            .fontWeight(FontWeight.Medium)
            .margin({
              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
            })
            .textAlign(TextAlign.Center)
            .width('30%')
        }
        .margin({
          bottom: $r('sys.float.ohos_id_elements_margin_vertical_l')
        })

        Refresh({
          refreshing: $$this.loading
        }) {
          List() {
            if (this.questionMarklogList.length === 0 && !this.loading) {
              ListItem() {
                Text('无数据')
              }
              .width('100%')
            }
            ForEach(this.questionMarklogList, (item: QuestionMarklogItem, index) => {
              ListItem() {
                Row() {
                  Text(item.questionName)
                    .enableAutoSpacing(true)
                    .textAlign(TextAlign.Center)
                    .width('30%')
                  Blank()
                    .width('5%')
                  Text(item.marked ? '是' : '否')
                    .textAlign(TextAlign.Center)
                    .width('30%')
                  Blank()
                    .width('5%')
                  Button('处理')
                    .width('30%')
                    .onClick(async () => {
                      this.dialogControllerProgress.open()
                      const marklogres = await yjRequestStream(this.context, '/getQuestionMarklogInfo', {
                        id: item.id
                      })
                      this.dialogControllerProgress.close()
                      if (marklogres !== 'fail') {
                        const markloginfo = JSON.parse(marklogres).data as QuestionMarklogInfo
                        this.answerImage = markloginfo.answerImage
                        this.traceImage = markloginfo.traceImage
                        this.marklogList = markloginfo.marklogList
                        this.markList = markloginfo.marklogList.map(item => {
                          return {
                            stepScore: item.markStepScore,
                            excellent: item.excellent,
                            typicalMistake: item.typicalMistake
                          } as MarkItem
                        })
                        this.questionReason = markloginfo.questionReason
                        this.questionNewAccount = markloginfo.questionNewAccount
                        this.studentAccount = markloginfo.studentAccount
                        this.showQuestionMarklogList = false
                      }
                    })
                }
              }
              .margin({
                top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
              })
            })
            if (this.endLoading) {
              ListItem() {
                LoadingProgress()
                  .width('20%')
              }
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })
              .width('100%')
            }
          }
          .onReachEnd(async () => {
            if (this.questionMarklogList.length > 0 && this.lastCount === 10) {
              this.endLoading = true
              const res = await yjRequest(this.context, '/getQuestionMarklogList', {
                id: this.examId,
                subject: this.subjectName,
                skip: this.questionMarklogList.length,
                limit: 10
              })
              this.endLoading = false
              if (res !== 'fail') {
                const questionMarklogArray = JSON.parse(res).data as QuestionMarklogItem[]
                this.lastCount = questionMarklogArray.length
                this.questionMarklogList = this.questionMarklogList.concat(questionMarklogArray)
              }
            }
          })
        }
        .keyboardShortcut('R', [ModifierKey.CTRL], () => {
          this.loading = true
        })
        .layoutWeight(1)
        .onRefreshing(async () => {
          this.questionMarklogList = []
          this.lastCount = -1
          const res = await yjRequest(this.context, '/getQuestionMarklogList', {
            id: this.examId,
            subject: this.subjectName,
            skip: 0,
            limit: 10
          })
          if (res !== 'fail') {
            this.questionMarklogList = JSON.parse(res).data as QuestionMarklogItem[]
            this.lastCount = this.questionMarklogList.length
          }
          this.loading = false
        })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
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
            this.isShowDealquestionSheet = false
          })

          Blank()
          Text('列表')
            .fontColor($r('sys.color.font_emphasize'))
            .onClick(() => {
              this.showQuestionMarklogList = true
              this.loading = true
            })
        }
        .width('100%')

        Row() {
          List() {
            if (this.marklogList.length > 0) {
              ListItem() {
                Text() {
                  Span('原因：')
                    .fontWeight(FontWeight.Medium)
                  Span(this.questionReason)
                }
                .enableAutoSpacing(true)
              }

              ListItem() {
                Text() {
                  Span('提交者：')
                    .fontWeight(FontWeight.Medium)
                  Span(this.questionNewAccount)
                }
              }
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })

              ListItem() {
                Text() {
                  Span('学生：')
                    .fontWeight(FontWeight.Medium)
                  Span(this.studentAccount)
                }
              }
              .margin({
                bottom: $r('sys.float.ohos_id_elements_margin_vertical_m'),
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })
            }
            ForEach(this.answerImage, (item: string, index) => {
              ListItem() {
                Stack() {
                  if (!item) {
                    Image($r('app.media.noimage'))
                  }
                  if (item) {
                    Image(item)
                    if (this.traceImage.length > 0) {
                      Image(this.traceImage[index])
                    }
                  }
                }
                .alignContent(Alignment.TopStart)
                .syncLoad(false)
                .onClick(async () => {
                  if (item) {
                    await saveImageDataurl(this.context, item)
                  }
                })
              }
            })
          }
          .width('60%')

          Blank()
            .width('5%')
          Column() {
            List() {
              ForEach(this.marklogList, (item: MarklogListItem, index) => {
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
                                .checked(this.markList[index].stepScore[stepScoreIndex] === stepScore)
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
                  }
                  .alignItems(HorizontalAlign.Start)
                }
                .margin({
                  top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
                })

                ListItem() {
                  Button('提交')
                    .width('100%')
                    .onClick(async () => {
                      if (this.traceImage.length === 0) {
                        for (let i = 0; i < this.answerImage.length; i++) {
                          const item = this.answerImage[i]
                          const image = await getTransparentImageDataurl(item)
                          this.traceImage.push(image)
                        }
                      }
                      for (let i = 0; i < this.markList.length; i++) {
                        const item = this.markList[i]
                        this.dialogControllerProgress.open()
                        const res = await yjRequest(this.context, '/submitQuestionMarklog', {
                          id: this.marklogList[i].id,
                          stepScore: item.stepScore,
                          traceImage: this.traceImage,
                          excellent: item.excellent,
                          typicalMistake: item.typicalMistake
                        })
                        this.dialogControllerProgress.close()
                        if (res !== 'fail') {
                          await promptAction.openToast({
                            message: '提交成功'
                          })
                          this.clear()
                        }
                      }
                    })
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
      if (deviceInfo.deviceType !== '2in1') {
        await lastWindow.setSpecificSystemBarEnabled('status', false, true)
        await lastWindow.setPreferredOrientation(window.Orientation.LANDSCAPE)
      }
      if (deviceInfo.deviceType === '2in1') {
        lastWindow.setWindowTitleButtonVisible(false, false, false)
      }
    })
    .onDisAppear(async () => {
      const lastWindow = await window.getLastWindow(this.context)
      if (deviceInfo.deviceType !== '2in1') {
        await lastWindow.setPreferredOrientation(window.Orientation.PORTRAIT)
        await lastWindow.setSpecificSystemBarEnabled('status', true, true)
      }
      if (deviceInfo.deviceType === '2in1') {
        lastWindow.setWindowTitleButtonVisible(true, true, true)
      }
      lastWindow.setWindowDecorVisible(true)
    })
    .bindSheet(this.showQuestionMarklogList!!, this.QuestionMarklogBuilder(), {
      preferType: SheetType.SIDE,
      title: {
        title: '列表'
      },
      systemMaterial: new uiMaterial.ImmersiveMaterial({
        style: uiMaterial.ImmersiveStyle.REGULAR
      })
    })
  }
}