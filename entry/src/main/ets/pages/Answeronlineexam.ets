import { common } from '@kit.AbilityKit'
import { LengthMetrics, LoadingDialog, promptAction } from '@kit.ArkUI'
import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { readUriImageDataurl } from '../common/File'
import { yjRequest, yjRequestStream } from '../common/Request'

interface Question {
  objectiveQuestion: QuestionItem[],
  subjectiveQuestionGroup: SubjectiveQuestionGroupItem[],
  optionalQuestion: OptionalQuestionItem[]
}

interface QuestionItem {
  name: string,
  option: string[],
  extra: boolean,
  question: string
}

interface SubjectiveQuestionGroupItem {
  name: string,
  option: string[],
  extra: boolean,
  question: QuestionItem[]
}

interface OptionalQuestionItem {
  name: string[],
  selectCount: number
}

interface Answer {
  objectiveQuestion: ObjectiveAnswerItem[],
  subjectiveQuestionGroup: SubjectiveAnswerItem[],
  optionalQuestion: string[][]
}

interface ObjectiveAnswerItem {
  name: string,
  answer: number[]
}

interface SubjectiveAnswerItem {
  name: string,
  answer: string
}

@ComponentV2
export default struct Answeronlineexam {
  @Consumer() isShowAnsweronlineexamSheet: boolean = false
  @Param examId: string = ''
  @Param subjectName: string = ''
  @Local question: Question | undefined = undefined
  @Local answer: Answer | undefined = undefined
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  build() {
    List() {
      if (this.question) {
        ForEach(this.question.objectiveQuestion, (item: QuestionItem, index) => {
          ListItem() {
            Row() {
              Text(item.name)
                .enableAutoSpacing(true)
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Column() {
                if (item.question) {
                  Image(item.question)
                    .margin({
                      bottom: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                }
                CheckboxGroup({
                  group: item.name
                })
                  .visibility(Visibility.None)
                Flex({
                  wrap: FlexWrap.Wrap,
                  space: {
                    main: LengthMetrics.vp(8),
                    cross: LengthMetrics.vp(8)
                  }
                }) {
                  ForEach(item.option, (optionItem: string, optionIndex) => {
                    Row() {
                      Checkbox({
                        name: optionItem,
                        group: item.name
                      })
                        .margin({
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                        })
                        .onChange(selected => {
                          if (this.answer) {
                            if (!selected) {
                              this.answer.objectiveQuestion[index].answer.splice(
                                this.answer.objectiveQuestion[index].answer.indexOf(optionIndex), 1)
                            }
                            if (selected) {
                              this.answer.objectiveQuestion[index].answer.push(optionIndex)
                            }
                          }
                        })
                      Text(optionItem)
                    }
                  })
                }
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
          }
          .borderColor($r('sys.color.font_primary'))
          .borderWidth(1)
          .borderRadius($r('sys.float.ohos_id_corner_radius_default_l'))
          .margin({
            top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
          .padding($r('sys.float.ohos_id_card_margin_middle'))
        })
        ForEach(this.question.subjectiveQuestionGroup, (item: SubjectiveQuestionGroupItem, index) => {
          ListItem() {
            Column() {
              ForEach(item.question, (questionItem: QuestionItem, index) => {
                Row() {
                  Text(questionItem.name)
                    .enableAutoSpacing(true)
                    .margin({
                      right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                    })
                  if (questionItem.question) {
                    Image(questionItem.question)
                  }
                }
                .margin({
                  top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
                })
              })
              Button('选择图片')
                .margin({
                  top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                })
                .width('100%')
                .onClick(async () => {
                  if (this.answer) {
                    try {
                      const photoPicker = new photoAccessHelper.PhotoViewPicker()
                      const pickerres = await photoPicker.select({
                        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
                        showDateOnScrollbar: true,
                        preferredCompatibleMode: photoAccessHelper.PreferredCompatibleMode.CURRENT,
                        maxSelectNumber: 1,
                        isOriginalSupported: false,
                        isDestroyedWithNavigation: true
                      })
                      if (pickerres.photoUris.length > 0) {
                        this.answer.subjectiveQuestionGroup[index].answer =
                          await readUriImageDataurl(pickerres.photoUris[0])
                        const temp = this.answer
                        this.answer = undefined
                        this.answer = temp
                      }
                    } catch {
                    }
                  }
                })
              if (this.answer && this.answer.subjectiveQuestionGroup[index].answer) {
                Button('删除图片')
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })
                  .role(ButtonRole.ERROR)
                  .width('100%')
                  .onClick(() => {
                    if (this.answer) {
                      const temp = this.answer
                      temp.subjectiveQuestionGroup[index].answer = ''
                      this.answer = undefined
                      this.answer = temp
                    }
                  })
                Image(this.answer.subjectiveQuestionGroup[index].answer)
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })
              }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .borderColor($r('sys.color.font_primary'))
          .borderWidth(1)
          .borderRadius($r('sys.float.ohos_id_corner_radius_default_l'))
          .margin({
            top: (index === 0 && this.question?.objectiveQuestion.length === 0) ? 0 :
              $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
          .padding($r('sys.float.ohos_id_card_margin_middle'))
        })
        if (this.question.optionalQuestion.length > 0) {
          ListItem() {
            Row() {
              Text('选做题号')
                .margin({
                  right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                })
              Column() {
                ForEach(this.question.optionalQuestion, (questionItem: OptionalQuestionItem, index) => {
                  Row() {
                    CheckboxGroup({
                      group: String(index)
                    })
                      .visibility(Visibility.None)
                    Flex({
                      wrap: FlexWrap.Wrap,
                      space: {
                        main: LengthMetrics.vp(8),
                        cross: LengthMetrics.vp(8)
                      }
                    }) {
                      ForEach(questionItem.name, (optionItem: string) => {
                        Row() {
                          Checkbox({
                            name: optionItem,
                            group: String(index)
                          })
                            .margin({
                              right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                            })
                            .onChange(async (selected) => {
                              if (this.answer) {
                                if (!selected) {
                                  this.answer.optionalQuestion[index].splice(
                                    this.answer.optionalQuestion[index].indexOf(optionItem), 1)
                                }
                                if (selected) {
                                  this.answer.optionalQuestion[index].push(optionItem)
                                  if (this.answer.optionalQuestion[index].length > questionItem.selectCount) {
                                    await promptAction.openToast({
                                      message: '超过最大选择数量'
                                    })
                                  }
                                }
                              }
                            })
                          Text(optionItem)
                        }
                      })
                    }
                  }
                  .margin({
                    top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })
                })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
          }
          .margin({
            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
        }
        ListItem() {
          Button('提交')
            .width('100%')
            .onClick(async () => {
              if (this.question && this.answer) {
                const promptAction = this.UIContext.getPromptAction()
                for (let i = 0; i < this.answer.optionalQuestion.length; i++) {
                  const item = this.answer.optionalQuestion[i]
                  if (item.length > this.question.optionalQuestion[i].selectCount) {
                    await promptAction.openToast({
                      message: '选做题组 ' + i + ' 超过最大选择数量'
                    })
                    return
                  }
                }
                const data = await promptAction.showDialog({
                  title: '提示',
                  message: '作答提交后，无法自行修改、撤回。确定提交？（提交成功后如需修改、撤回，请联系考试管理员删除作答记录）',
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
                  this.dialogControllerProgress.open()
                  const res = await yjRequest(this.context, '/newAnswer', {
                    id: this.examId,
                    subject: this.subjectName,
                    answer: this.answer
                  })
                  this.dialogControllerProgress.close()
                  if (res !== 'fail') {
                    await promptAction.openToast({
                      message: '提交成功'
                    })
                    this.isShowAnsweronlineexamSheet = false
                  }
                }
              }
            })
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
    .onAppear(async () => {
      this.dialogControllerProgress.open()
      const res = await yjRequestStream(this.context, '/getOnlineExamQuestion', {
        id: this.examId,
        subject: this.subjectName
      })
      this.dialogControllerProgress.close()
      if (res !== 'fail') {
        this.question = JSON.parse(res).data as Question
        this.answer = {
          objectiveQuestion: this.question .objectiveQuestion.map(item => {
            return {
              name: item.name,
              answer: []
            } as ObjectiveAnswerItem
          }),
          subjectiveQuestionGroup: this.question .subjectiveQuestionGroup.map(item => {
            return {
              name: item.name,
              answer: ''
            } as SubjectiveAnswerItem
          }),
          optionalQuestion: Array.from<number, string[]>({
            length: this.question.optionalQuestion.length
          }, () => [])
        }
      }
    })
  }
}