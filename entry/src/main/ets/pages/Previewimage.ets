@ComponentV2
export default struct Previewimage {
  @Param image: string = ''

  build() {
    List() {
      ListItem() {
        Image(this.image)
      }
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
  }
}