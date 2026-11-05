import { uniformTypeDescriptor } from '@kit.ArkData'
import { util } from '@kit.ArkTS'
import { promptAction } from '@kit.ArkUI'
import { fileIo, fileUri, picker } from '@kit.CoreFileKit'
import { fileManagerService } from '@kit.FileManagerServiceKit'
import { image } from '@kit.ImageKit'
import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { pdfService } from '@kit.PDFKit'

export async function read(path: string) {
  try {
    const filestring = await fileIo.readText(path)
    return filestring
  } catch (err) {
    await promptAction.openToast({
      message: '发生错误，错误码：' + err.code + (err.message ? '，错误信息：' + err.message : '')
    })
    return 'fail'
  }
}

export async function readUri(uri: string) {
  try {
    const file = fileIo.openSync(uri)
    const size = fileIo.statSync(uri).size
    const filebuffer = new ArrayBuffer(size)
    await fileIo.read(file.fd, filebuffer)
    fileIo.closeSync(file)
    const decoder = util.TextDecoder.create()
    return decoder.decodeToString(new Uint8Array(filebuffer))
  } catch (err) {
    await promptAction.openToast({
      message: '发生错误，错误码：' + err.code + (err.message ? '，错误信息：' + err.message : '')
    })
    return 'fail'
  }
}

export async function readUriImageDataurl(uri: string) {
  try {
    const file = fileIo.openSync(uri)
    const size = fileIo.statSync(uri).size
    const filebuffer = new ArrayBuffer(size)
    await fileIo.read(file.fd, filebuffer)
    fileIo.closeSync(file)
    const base64 = new util.Base64Helper().encodeToStringSync(new Uint8Array(filebuffer))
    return 'data:image/' + uri.slice(uri.lastIndexOf('.') + 1) + ';base64,' + base64
  } catch (err) {
    await promptAction.openToast({
      message: '发生错误，错误码：' + err.code + (err.message ? '，错误信息：' + err.message : '')
    })
    return 'fail'
  }
}

export async function getDataurlImageSize(dataurl: string): Promise<image.Size> {
  if (!dataurl) {
    return {
      height: 0,
      width: 0
    }
  }
  const base64 = dataurl.split(',')[1]
  const decoded = new util.Base64Helper().decodeSync(base64)
  const imageSource = image.createImageSource(decoded.buffer)
  const imageInfo = await imageSource.getImageInfo()
  await imageSource.release()
  return imageInfo.size
}

export async function getRawFileImageSize(context: Context, name: string) {
  const fileData = context.resourceManager.getRawFileContentSync(name)
  const imageSource = image.createImageSource(fileData.buffer)
  const imageInfo = await imageSource.getImageInfo()
  await imageSource.release()
  return imageInfo.size
}

export async function getDataurlImagePixelMap(dataurl: string) {
  const base64 = dataurl.split(',')[1]
  const decoded = new util.Base64Helper().decodeSync(base64)
  const imageSource = image.createImageSource(decoded.buffer)
  const imagePixelMap = await imageSource.createPixelMap()
  await imageSource.release()
  return imagePixelMap
}

export async function getRawFileImagePixelMap(context: Context, name: string) {
  const fileData = context.resourceManager.getRawFileContentSync(name)
  const imageSource = image.createImageSource(fileData.buffer)
  const imagePixelMap = await imageSource.createPixelMap()
  await imageSource.release()
  return imagePixelMap
}

export async function getTransparentImageDataurl(dataurl: string) {
  if (!dataurl) {
    return ''
  }
  const size = await getDataurlImageSize(dataurl)
  const imagePixelMap = image.createEmptyPixelMap({
    size: {
      height: size.height,
      width: size.width
    }
  })
  const imagePacker = image.createImagePacker()
  const res = await imagePacker.packToData(imagePixelMap, {
    format: 'image/png',
    quality: 100
  })
  await imagePacker.release()
  await imagePixelMap.release()
  return 'data:image/png;base64,' + new util.Base64Helper().encodeToStringSync(new Uint8Array(res))
}

export function getRawFileImageDataurl(context: Context, name: string) {
  const fileData = context.resourceManager.getRawFileContentSync(name)
  return 'data:image/png;base64,' + new util.Base64Helper().encodeToStringSync(fileData)
}

export async function write(path: string, content: string) {
  try {
    const dir = path.substring(0, path.lastIndexOf('/'))
    if (!fileIo.accessSync(dir)) {
      await fileIo.mkdir(dir, true)
    }
    const file = fileIo.openSync(path, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC)
    await fileIo.write(file.fd, content)
    fileIo.closeSync(file)
  } catch (err) {
    await promptAction.openToast({
      message: '发生错误，错误码：' + err.code + (err.message ? '，错误信息：' + err.message : '')
    })
  }
}

export async function writeUri(uri: string, content: string) {
  try {
    const file = fileIo.openSync(uri, fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC)
    await fileIo.write(file.fd, content)
    fileIo.closeSync(file)
  } catch (err) {
    await promptAction.openToast({
      message: '发生错误，错误码：' + err.code + (err.message ? '，错误信息：' + err.message : '')
    })
  }
}

export async function saveImageDataurl(context: Context, dataurl: string) {
  if (!fileIo.accessSync(context.tempDir + '/image/')) {
    await fileIo.mkdir(context.tempDir + '/image/')
  }
  const houzhui = dataurl.split(';')[0].split('/')[1]
  const path = context.tempDir + '/image/' + Date.now() + '.' + houzhui
  const base64 = dataurl.split(',')[1]
  const decoded = new util.Base64Helper().decodeSync(base64)
  const file = fileIo.openSync(path, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC)
  await fileIo.write(file.fd, decoded.buffer)
  fileIo.closeSync(file)
  const uri = fileUri.getUriFromPath(path)
  const phAccessHelper = photoAccessHelper.getPhotoAccessHelper(context)
  const uris = await phAccessHelper.showAssetsCreationDialog([uri], [{
    fileNameExtension: houzhui,
    photoType: photoAccessHelper.PhotoType.IMAGE
  }])
  await phAccessHelper.release()
  if (uris.length === 1) {
    const srcFile = fileIo.openSync(uri)
    const destFile = fileIo.openSync(uris[0], fileIo.OpenMode.WRITE_ONLY)
    await fileIo.copyFile(srcFile.fd, destFile.fd)
    fileIo.closeSync(srcFile)
    fileIo.closeSync(destFile)
    await promptAction.openToast({
      message: '保存成功'
    })
  }
  await fileIo.unlink(path)
}

export async function savePdf(context: Context, images: string[], name: string) {
  if (!fileIo.accessSync(context.tempDir + '/pdf/')) {
    await fileIo.mkdir(context.tempDir + '/pdf/')
  }
  if (!fileIo.accessSync(context.tempDir + '/image/')) {
    await fileIo.mkdir(context.tempDir + '/image/')
  }
  const pdfDocument = new pdfService.PdfDocument()
  for (let i = 0; i < images.length; i++) {
    const image = images[i]
    if (image) {
      const houzhui = image.split(';')[0].split('/')[1]
      const path = context.tempDir + '/image/' + Date.now() + '.' + houzhui
      const base64 = image.split(',')[1]
      const decoded = new util.Base64Helper().decodeSync(base64)
      const file = fileIo.openSync(path, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC)
      await fileIo.write(file.fd, decoded.buffer)
      fileIo.closeSync(file)
      const size = await getDataurlImageSize(image)
      const pageCount = pdfDocument.getPageCount()
      if (pageCount !== 0) {
        pdfDocument.insertBlankPage(pageCount, size.width, size.height)
      }
      if (pageCount === 0) {
        pdfDocument.createDocument(size.width, size.height)
      }
      const page = pdfDocument.getPage(pageCount)
      page.addImageObject(path, 0, 0, size.width, size.height)
      await fileIo.unlink(path)
    }
  }
  const path = context.tempDir + '/pdf/' + Date.now() + '.pdf'
  pdfDocument.saveDocument(path)
  const uri = fileUri.getUriFromPath(path)
  const documentSaveOptions = new picker.DocumentSaveOptions()
  documentSaveOptions.newFileNames = [name]
  documentSaveOptions.fileSuffixChoices = ['.pdf']
  const documentViewPicker = new picker.DocumentViewPicker(context)
  const uris = await documentViewPicker.save(documentSaveOptions)
  if (uris.length === 1) {
    const srcFile = fileIo.openSync(uri)
    const destFile = fileIo.openSync(uris[0], fileIo.OpenMode.WRITE_ONLY)
    await fileIo.copyFile(srcFile.fd, destFile.fd)
    fileIo.closeSync(srcFile)
    fileIo.closeSync(destFile)
    await promptAction.openToast({
      message: '导出成功'
    })
  }
  await fileIo.unlink(path)
  pdfDocument.releaseDocument()
}

export function getFileSize(path: string) {
  try {
    return fileIo.statSync(path).size
  } catch {
    return 0
  }
}

export async function getDirectorySize(path: string) {
  let totalSize = 0
  try {
    const fileNames = await fileIo.listFile(path, {
      recursion: true
    })
    fileNames.forEach(item => {
      const fileStat = fileIo.statSync(path + item)
      if (!fileStat.isDirectory()) {
        totalSize += fileStat.size
      }
    })
  } catch {
  }
  return totalSize
}

export function getFileTypeIcon(name: string) {
  let houzhui = ''
  const lastDotIndex = name.lastIndexOf('.')
  if (lastDotIndex !== -1) {
    houzhui = '.' + name.slice(lastDotIndex + 1)
  }
  try {
    const fileType = uniformTypeDescriptor.getUniformDataTypeByFilenameExtension(houzhui)
    return fileManagerService.getFileIconSync(fileType)
  } catch {
    return fileManagerService.getFileIconSync('.aaa')
  }
}