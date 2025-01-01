//
//  DocumentsListVC.swift
//  iTask
//
//  Created by Intelli on 2020-01-03.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import SDWebImage
import AVFoundation
import TLPhotoPicker
import MobileCoreServices
import Photos
import AVKit
import Alamofire
import QuickLook

class DocumentsListVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UIImagePickerControllerDelegate, UINavigationControllerDelegate,TLPhotosPickerViewControllerDelegate, UIDocumentPickerDelegate, QLPreviewControllerDataSource {

    @IBOutlet weak var tblAttachmentList: UITableView!
    @IBOutlet weak var lblProjectName: UILabel!
    @IBOutlet weak var lblMembersName: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var vw_header: UIView!
    @IBOutlet var cns_vw_header_height: NSLayoutConstraint!
    @IBOutlet weak var lblPageTitle: UILabel!
    
    let imagePicker = UIImagePickerController()
    let customImagePicker = CustomPhotoPickerViewController()
    var arDocuments : [clsDocument] = []
    var ProjectTaskId = 0
    var PrjName = ""
    var MemberNames = ""
    let maximumAllowedAttachments = 7
    let MessageMaximumAttachments = "Maximum 7 attachments can be added."
    let MessageMaximumFileSize = "Total Attachments size must be less than 30 MB."
    let MaxTotalUploadFilesSizeInMB = 30.0
    var TotalAddedSize = 0.0
    var selectedAssets = [PHAsset]()
    var CapturedImage : Data? = nil
    var SelectedImages : [Data] = []
    var CapturedVideo : URL? = nil
    var SelectedVideos : [URL] = []
    var SelectedVidThumbs : [UIImage] = []
    var SelectedDocuments : [URL] = []
    var VideoCompressionStatus : [(URL, Bool)] = []
    var SelectedAssetsSize = 0.0
    lazy var previewItem = NSURL()
    var type = ""
    var level = 0
    var isCreator = 0
    var isAssignedToMe = 0
    var SelectedImageNames : [String] = []
    var SelectedVideoNames : [String] = []
    var SelectedIndexForOperations = 0
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
//        self.tblAttachmentList.register(UINib(nibName: "DocAttachmentListTblCell", bundle: nil), forCellReuseIdentifier: "DocAttachmentListTblCell")
//        self.tblAttachmentList.register(UINib(nibName: "MediaAttachmentListTblCell", bundle: nil), forCellReuseIdentifier: "MediaAttachmentListTblCell")
        
        self.tblAttachmentList.register(UINib(nibName: "AttachmentListTblCell", bundle: nil), forCellReuseIdentifier: "AttachmentListTblCell")
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
               self.cns_vw_header_height.constant = 56
        }
        
        self.imagePicker.delegate = self
        self.customImagePicker.delegate = self
        var configure = TLPhotosPickerConfigure()
        configure.numberOfColumn = 3
        configure.maxSelectedAssets = self.maximumAllowedAttachments
        customImagePicker.configure = configure
        
        self.lblProjectName.text = self.PrjName.uppercased()
        self.lblMembersName.text = self.MemberNames
        self.callDocumentListService()
        
        NotificationCenter.default.addObserver(self, selector: #selector(UpdateDocumentList), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateDocumentList), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDeleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromProject), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(RemovedFromTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromTask), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(AssignedTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAssignedTask), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(OtherMembersUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyOtherMembersUpdated), object: nil)
        // Do any additional setup after loading the view.
    }
    
    @objc func UpdateDocumentList(notification : NSNotification)
    {
          if(self.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as! Int)
          {
              self.callDocumentListService()
          }
    }
    
    @objc func OtherMembersUpdated(notification : NSNotification)
    {
        if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == "task")
        {
              if(self.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
              {
                     self.lblMembersName.text = (notification.userInfo![PushNotificationKeysConstant.keyMembers] as? [String])!.joined(separator: ",")
              }
        }
        else if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == "project")
        {
              if(self.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
              {
                     self.lblMembersName.text = (notification.userInfo![PushNotificationKeysConstant.keyMembers] as? [String])!.joined(separator: ",")
              }
        }
    }
    
    @objc func AssignedTask(notification : NSNotification)
    {
      // self.isAssignedToMe = 1
    }
    
    @objc func RemovedFromTask(notification : NSNotification)
    {
       //self.isAssignedToMe = 0
        if(self.ProjectTaskId  == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
        {
            AppDelegate.sharedDelegate().window?.makeToast("You are removed from the task \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\".")
            self.navigationController?.popToRootViewController(animated: false)
        }
        else if(notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != "")
        {
            let ChildAr = (notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String)?.split(separator: ",").map({ Int($0)})
            if(ChildAr!.contains(self.ProjectTaskId))
            {
                AppDelegate.sharedDelegate().window?.makeToast("You are removed from the task \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\".")
                self.navigationController?.popToRootViewController(animated: false)
            }
        }
    }
    
    @objc func ProjectTaskDeleted(notification : NSNotification)
    {
        if(self.ProjectTaskId  == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
        {
           if(notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeRemove)
            {
                AppDelegate.sharedDelegate().window?.makeToast("You are removed from the \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\".")
            }
            else if(notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeDelete)
            {
                AppDelegate.sharedDelegate().window?.makeToast("The \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\" is deleted.")
            }
            self.navigationController?.popToRootViewController(animated: false)
        }
        else if(notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != nil && notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != "")
        {
             let ChildAr = (notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String)?.split(separator: ",").map({ Int($0)})
             if(ChildAr!.contains(self.ProjectTaskId))
             {
                 if(notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeDelete)
                 {
                      AppDelegate.sharedDelegate().window?.makeToast("The \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\" is deleted.")
                 }
                 else if(notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeRemove)
                 {
                      AppDelegate.sharedDelegate().window?.makeToast("You are removed from the \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\".")
                }
                self.navigationController?.popToRootViewController(animated: false)
            }
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnAttachmentClicked(_ sender: Any)
    {
        if(self.type == "project" && self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyAddDocument]!.stringValue == PermissionTo.keyCreator)
        {
            self.showMessageAlert(message: "You are not allowed to add attachment.")
            return
        }
        else if(self.type == "project" && self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyAddDocument]!.stringValue == PermissionTo.keyCreator)
        {
            self.showMessageAlert(message: "You are not allowed to add attachment.")
            return
        }
        else if(self.type == "task" &&  self.isCreator == 0)
        {
            if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyAddDocument]!.stringValue == PermissionTo.keyCreator)
            {
                    self.showMessageAlert(message: "You are not allowed to add attachment.")
                    return
            }
            else if(self.isAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyAddDocument]!.stringValue == PermissionTo.keyTaskMembers)
            {
                    self.showMessageAlert(message: "You are not allowed to add attachment.")
                    return
            }
        }
        
        if(self.arDocuments.count == self.maximumAllowedAttachments)
        {
            self.showMessageAlert(message: self.MessageMaximumAttachments)
            return
        }
        
         let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
         
         let cmAction  = UIAlertAction(title: "Camera", style: .default , handler:{ (UIAlertAction)in
                
                if (UIImagePickerController.isSourceTypeAvailable(.camera))
                {
                    self.imagePicker.allowsEditing = false
                    self.imagePicker.sourceType = .camera
                    self.imagePicker.mediaTypes = [kUTTypeImage, kUTTypeMovie] as [String]
                    self.present(self.imagePicker, animated: true, completion: nil)
                }
         
            })
         alert.addAction(cmAction)
         
         alert.addAction(UIAlertAction(title: "Photo & Video Library", style: .default , handler:{ (UIAlertAction)in
//             self.imagePicker.allowsEditing = false
//             self.imagePicker.sourceType = .photoLibrary
//             self.imagePicker.mediaTypes = [kUTTypeImage, kUTTypeMovie] as [String]
//             self.present(self.imagePicker, animated: true, completion: nil)
            
            self.customImagePicker.selectedAssets.removeAll()
            self.customImagePicker.reloadCollectionView()
            
            self.customImagePicker.configure.maxSelectedAssets = 7 - self.arDocuments.count
            
            self.present(self.customImagePicker, animated: true, completion: nil)
         }))
        
         alert.addAction(UIAlertAction(title: "Document", style: .default , handler:{ (UIAlertAction)in
            let importMenu = UIDocumentPickerViewController(documentTypes: [String(kUTTypePDF),String(kUTTypeSpreadsheet),String(kUTTypePresentation),String((kUTTypeZipArchive)), String(kUTTypeText), String(kUTTypeCommaSeparatedText),String(kUTTypeRTF),String(kUTTypeJSON),String(kUTTypeHTML),String(kUTTypeXML),String(kUTTypeAudiovisualContent),String(kUTTypeMovie),String(kUTTypeVideo),String(kUTTypeAudio),String(kUTTypeQuickTimeMovie),String(kUTTypeMPEG),String(kUTTypeMP3),String(kUTTypeMPEG4),String(kUTTypeAVIMovie),String(kUTTypeMIDIAudio),"com.microsoft.word.doc","org.openxmlformats.wordprocessingml.document"], in: .import)
             importMenu.delegate = self
             importMenu.modalPresentationStyle = .formSheet
             if #available(iOS 11.0, *) {
                        importMenu.allowsMultipleSelection = true
             }
             self.present(importMenu, animated: true, completion: nil)
         }))
         
         alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler:{ (UIAlertAction)in
             print("User click Dismiss button")
         }))
         
        DispatchQueue.main.async
        {
            if ( UIDevice.current.model.range(of: "iPad") != nil)
            {
                alert.popoverPresentationController?.sourceView = self.view
                alert.popoverPresentationController?.sourceRect = self.view.bounds
                self.present(alert, animated: true, completion: nil)
            }
            else
            {
                self.present(alert, animated: true, completion: nil)
            }
        }
   
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return self.arDocuments.count
    }
      
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        //return ((self.arDocuments[indexPath.row].DocType == "document") ? 55.0 : 150.0)
        return UITableView.automaticDimension
    }
      
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AttachmentListTblCell", for: indexPath) as! AttachmentListTblCell
        cell.selectionStyle = .none
        
        cell.lblUploaderName.text = self.arDocuments[indexPath.row].DocUploadedByName
        cell.lblUploadedDate.text = self.arDocuments[indexPath.row].DpcUploadedTime
        
        cell.btnThumb.tag = indexPath.row
        cell.btnThumb.addTarget(self, action: #selector(btnShowOptions(_:)), for: .touchUpInside)
        
        cell.btnImgName.tag = indexPath.row
        cell.btnImgName.addTarget(self, action: #selector(btnShowOptions(_:)), for: .touchUpInside)
        
        cell.btnRowClick.tag = indexPath.row
        cell.btnRowClick.addTarget(self, action: #selector(btnShowOptions(_:)), for: .touchUpInside)
        
//        let ar = self.arDocuments[indexPath.row].DocName!.components(separatedBy: "iT@sk$")
//        cell.btnImgName.setTitle((ar.count > 1) ? ar[ar.count-1] :ar[0], for: .normal)
        cell.btnImgName.setTitle(self.arDocuments[indexPath.row].OnlyDocOriginalName!, for: .normal)
        //.lowercased().capitalized
//        prefix(1).uppercased() + self.lowercased().dropFirst()
        if(self.arDocuments[indexPath.row].DocType == "image")
        {
            cell.btnThumb!.sd_imageIndicator = SDWebImageActivityIndicator.gray
            cell.btnThumb!.sd_setImage(with: URL(string: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20())!, for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
        }
        else if(self.arDocuments[indexPath.row].DocType == "video")
        {            
            cell.btnThumb!.sd_imageIndicator = SDWebImageActivityIndicator.gray
            if(self.arDocuments[indexPath.row].DocThumb.count > 0)
            {
                cell.btnThumb!.sd_setImage(with: URL(string: self.arDocuments[indexPath.row].DocThumb.ChangeSpacetoPer20())!, for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
            }
        }
        else
        {
            let abcd : NSString = self.arDocuments[indexPath.row].DocName! as NSString
            
            switch abcd.pathExtension {
            case "avi":
                cell.btnThumb!.setImage(UIImage(named: "icon_avi"), for: .normal)
            case "doc":
                cell.btnThumb!.setImage(UIImage(named: "icon_doc"), for: .normal)
            case "docx":
                cell.btnThumb!.setImage(UIImage(named: "icon_docx"), for: .normal)
            case "eps":
                cell.btnThumb!.setImage(UIImage(named: "icon_eps"), for: .normal)
            case "html":
                cell.btnThumb!.setImage(UIImage(named: "icon_html"), for: .normal)
            case "mp3":
                cell.btnThumb!.setImage(UIImage(named: "icon_mp3"), for: .normal)
            case "pdf":
                cell.btnThumb!.setImage(UIImage(named: "icon_pdf"), for: .normal)
            case "ppt":
                cell.btnThumb!.setImage(UIImage(named: "icon_ppt"), for: .normal)
            case "rar":
                cell.btnThumb!.setImage(UIImage(named: "icon_rar"), for: .normal)
            case "zip":
                cell.btnThumb!.setImage(UIImage(named: "icon_zip"), for: .normal)
            default:
                cell.btnThumb!.setImage(UIImage(named: "icon_default_doc"), for: .normal)
            }
        }
        return cell
        
//          if(self.arDocuments[indexPath.row].DocType == "document")
//          {
//              let cell = tableView.dequeueReusableCell(withIdentifier: "DocAttachmentListTblCell", for: indexPath) as! DocAttachmentListTblCell
//              cell.selectionStyle = .none
//
//              cell.btn_remove.tag = indexPath.row
//              cell.btn_remove.addTarget(self, action: #selector(btnRemoveAttachmentClicked(_:)), for: .touchUpInside)
//              let ar = self.arDocuments[indexPath.row].DocName!.components(separatedBy: "iT@sk$")
//              cell.lblTitle.text = (ar.count > 1) ? ar[ar.count-1] :ar[0]
//              return cell
//          }
//          else
//          {
//              let cell = tableView.dequeueReusableCell(withIdentifier: "MediaAttachmentListTblCell", for: indexPath) as! MediaAttachmentListTblCell
//              cell.selectionStyle = .none
//
//              cell.btn_remove.tag = indexPath.row
//              cell.btn_remove.addTarget(self, action: #selector(btnRemoveAttachmentClicked(_:)), for: .touchUpInside)
//
//              if(self.arDocuments[indexPath.row].DocType == "image")
//              {
//                  cell.imgMedia!.sd_imageIndicator = SDWebImageActivityIndicator.gray
//                  cell.imgMedia!.sd_setImage(with: URL(string: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20() )!, placeholderImage: nil, options: .refreshCached, completed: nil)
//                  cell.imgVideoIcon.isHidden = true
//              }
//              else if(self.arDocuments[indexPath.row].DocType == "video")
//              {
////                do {
////                      let asset = AVAsset(url: URL(string:  self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20())!)
////                      let imageGenerator = AVAssetImageGenerator(asset: asset)
////                      imageGenerator.appliesPreferredTrackTransform = true
////                      let time = CMTimeMake(value: 0, timescale: 1)
////                      let imageRef = try imageGenerator.copyCGImage(at: time, actualTime: nil)
////                      cell.imgMedia.image = UIImage(cgImage:imageRef)
//                        cell.imgMedia!.sd_imageIndicator = SDWebImageActivityIndicator.gray
//                cell.imgMedia!.sd_setImage(with: URL(string: self.arDocuments[indexPath.row].DocThumb.ChangeSpacetoPer20() )!, placeholderImage: nil, options: .refreshCached, completed: nil)
////                            { (image, err, cacheType, url) in
////                                            if let img = image
////                                            {
////                                                cell.imgMedia!.image = img
////                                                    //.scaleAndRotateImages()
////                                            }
////                        })
////                }
////                catch{}
//
//                  cell.imgVideoIcon.isHidden = false
//              }
//
//              return cell
//
//          }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool
    {
        return true
    }
    
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]?
    {
        let deleteAction = UITableViewRowAction(style: .default, title: "Delete") { action, index in
          print("Delete")
            self.performDeleteAction(indx : indexPath.row)
        }
        return [deleteAction]
    }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: NSError?, contextInfo: UnsafeRawPointer) {
        if error != nil {
            // we got back an error!
           AppDelegate.sharedDelegate().window!.makeToast("Error while Downloading.")
        } else {
            AppDelegate.sharedDelegate().window!.makeToast("Download Completed.")
        }
    }
    
    @objc func btnShowOptions(_ sender: Any)
    {

        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblAttachmentList)
        if let indexPath = self.tblAttachmentList.indexPathForRow(at: hitPoint)
        {
                  
            self.SelectedIndexForOperations = indexPath.row
            let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            let DwldAction  = UIAlertAction(title: "Download", style: .default , handler:{ (UIAlertAction)in
                    DispatchQueue.main.async
                    {
                        self.view.makeToast("Downloading...")
                    }
                    if(self.arDocuments[indexPath.row].DocType == "image")
                    {
                        if let url = URL(string: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20()),
                            let data = try? Data(contentsOf: url),
                            let image = UIImage(data: data) {
                                UIImageWriteToSavedPhotosAlbum(image, self, #selector(self.image(_:didFinishSavingWithError:contextInfo:)), nil)
                            }
                    }
                    else if(self.arDocuments[indexPath.row].DocType == "video")
                    {
                        DispatchQueue.global(qos: .background).async
                        {
                            if let url = URL(string: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20()),
                                let urlData = NSData(contentsOf: url)
                                {
                                    let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0];
                                    let abcd = url.lastPathComponent.components(separatedBy: "iT@sk$")
                                    let filePath="\(documentsPath)/\((abcd.count > 1) ? abcd[abcd.count-1] : abcd[0])"
                                    DispatchQueue.main.async
                                    {
                                        urlData.write(toFile: filePath, atomically: true)
                                        PHPhotoLibrary.shared().performChanges({
                                            PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: URL(fileURLWithPath: filePath))
                                            })
                                            { completed, error in
                                                DispatchQueue.main.async
                                                {
                                                    if completed
                                                    {
                                                        AppDelegate.sharedDelegate().window!.makeToast("Download Completed.")
                                                    }
                                                    else if (error != nil)
                                                    {
                                                        AppDelegate.sharedDelegate().window!.makeToast("Error while Downloading.")
                                                    }
                                                }
                                        }
                                    }
                                }
                        }
                    }
                    else if(self.arDocuments[indexPath.row].DocType == "document")
                    {
                        let itemUrl = URL(string: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20())
                      //  self.DownloadDocumentTypeFile(urlString: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20())
                        self.downloadfile(itemUrl: itemUrl!, completion: {(success, fileLocationURL, message) in

                            DispatchQueue.main.async
                            {
                                self.view.isUserInteractionEnabled = true
                                self.act_indicator.stopAnimating()

                                if success
                                {
    //                                if(message == "FileExist")
    //                                {
    //                                    self.view.makeToast("File already Exist.")
    //                                }
    //                                else
    //                                {
                                        AppDelegate.sharedDelegate().window!.makeToast("Download Completed.")
                                        let activityViewController = UIActivityViewController(activityItems: [fileLocationURL!] , applicationActivities: nil)

                                              if ( UIDevice.current.model.range(of: "iPad") != nil)
                                              {
                                                    activityViewController.popoverPresentationController?.sourceView = self.view
                                                    activityViewController.popoverPresentationController?.sourceRect = self.view.bounds
                                                    self.present(activityViewController, animated: true, completion: nil)
                                              }
                                              else
                                              {
                                                   self.present(activityViewController, animated: true, completion: nil)
                                              }
                    
                                   // }
                                }
                                else
                                {
                                      AppDelegate.sharedDelegate().window!.makeToast("Error while Downloading.")
                                }
                            }
                      })
                    }
            })
            alert.addAction(DwldAction)
        
            let itemUrl = URL(string: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20())
            if(self.arDocuments[indexPath.row].DocType != "document" || ((self.arDocuments[indexPath.row].DocType == "document") && (itemUrl?.pathExtension == "doc" || itemUrl?.pathExtension == "xls" || itemUrl?.pathExtension == "ppt" || itemUrl?.pathExtension == "pdf" || itemUrl?.pathExtension == "docx" || itemUrl?.pathExtension == "xlsx" || itemUrl?.pathExtension == "pptx" || itemUrl?.pathExtension == "csv" || itemUrl?.pathExtension == "txt" || itemUrl?.pathExtension == "rtf" || itemUrl?.pathExtension == "pages" || itemUrl?.pathExtension == "key")) )
            {
                let vwAction  = UIAlertAction(title: "View", style: .default , handler:{ (UIAlertAction) in
                
                    if(self.arDocuments[indexPath.row].DocType == "image")
                    {
                        let FullImgVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "FullmageVC") as! FullmageVC
                        FullImgVC.imgURL = self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20()
                        self.navigationController?.pushViewController(FullImgVC, animated: false)
                    }
                    else if(self.arDocuments[indexPath.row].DocType == "video")
                    {
                          let videoURL = URL(string: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20())
                          let player = AVPlayer(url: videoURL!)
                          let playerViewController = AVPlayerViewController()
                          playerViewController.player = player
                          self.present(playerViewController, animated: true) {
                              playerViewController.player!.play()
                          }
                    }
                    else
                    {
                       
                       self.view.isUserInteractionEnabled = false
                       self.act_indicator.startAnimating()
                        
                       self.downloadfile(itemUrl: itemUrl!, completion: {(success, fileLocationURL, message) in
                            
                        DispatchQueue.main.async {
                            self.view.isUserInteractionEnabled = true
                            self.act_indicator.stopAnimating()
                        }
                            
                            if success
                            {
                                if(itemUrl?.pathExtension == "doc" || itemUrl?.pathExtension == "xls" || itemUrl?.pathExtension == "ppt" || itemUrl?.pathExtension == "pdf" || itemUrl?.pathExtension == "docx" || itemUrl?.pathExtension == "xlsx" || itemUrl?.pathExtension == "pptx" || itemUrl?.pathExtension == "csv" || itemUrl?.pathExtension == "txt" || itemUrl?.pathExtension == "rtf" || itemUrl?.pathExtension == "pages" || itemUrl?.pathExtension == "key")
                                   {
                                
                                           // Set the preview item to display======
                                           self.previewItem = fileLocationURL! as NSURL
                                           // Display file
                                           let previewController = QLPreviewController()
                                           previewController.dataSource = self
                                           DispatchQueue.main.async {
                                                if ( UIDevice.current.model.range(of: "iPad") != nil)
                                                {
                                                      previewController.popoverPresentationController?.sourceView = self.view
                                                      previewController.popoverPresentationController?.sourceRect = self.view.bounds
                                                      self.present(previewController, animated: true, completion: nil)
                                                }
                                                else
                                                {
                                                    self.present(previewController, animated: true, completion: nil)
                                                }
                                           }
                                   }
                                   else
                                   {
                                           let activityViewController = UIActivityViewController(activityItems: [fileLocationURL!] , applicationActivities: nil)
                                           DispatchQueue.main.async {
                                               if ( UIDevice.current.model.range(of: "iPad") != nil)
                                               {
                                                     activityViewController.popoverPresentationController?.sourceView = self.view
                                                     activityViewController.popoverPresentationController?.sourceRect = self.view.bounds
                                                     self.present(activityViewController, animated: true, completion: nil)
                                               }
                                               else
                                               {
                                                    self.present(activityViewController, animated: true, completion: nil)
                                               }
                                           }
                                   }
                            }
                            else
                            {
                                   self.view.makeToast("Unable to process attachment.")
                            }
                       })
                    }
                })
                alert.addAction(vwAction)
            }

            alert.addAction(UIAlertAction(title: "Delete", style: .default , handler: DeleteConfirm))
               
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler:{ (UIAlertAction) in
                print("User click Dismiss button")
            }))
               
            DispatchQueue.main.async
            {
               if ( UIDevice.current.model.range(of: "iPad") != nil)
               {
                   alert.popoverPresentationController?.sourceView = self.view
                   alert.popoverPresentationController?.sourceRect = self.view.bounds
                   self.present(alert, animated: true, completion: nil)
               }
               else
               {
                   self.present(alert, animated: true, completion: nil)
               }
            }
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
                
//                self.view.makeToast("Attachment is being downloaded.")
//                print("its clicked")
//                let fileURL = URL(string: self.arDocuments[indexPath.row].DocURL.ChangeSpacetoPer20())!
//                let documentsUrl:URL =  (FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first as URL?)!
//
//                //let appPath = documentsUrl.appendingPathComponent("iTask")
//
//                let destinationFileUrl = documentsUrl.appendingPathComponent("\(fileURL.lastPathComponent)")
//                try? FileManager.default.removeItem(at: destinationFileUrl)
//                let destination = DownloadRequest.suggestedDownloadDestination(for: .documentDirectory)
//
//                Alamofire.download(
//                    fileURL,
//                    method: .get,
//                    parameters: nil,
//                    encoding: JSONEncoding.default,
//                    headers: nil,
//                    to: destination).downloadProgress(closure: { (progress) in
//                        //progress closure
//                    }).response(completionHandler: { (DefaultDownloadResponse) in
//                        print("response is here")
//                        AppDelegate.sharedDelegate().window?.makeToast("Attachment downloaded successfully.")
////                        do {
////                            try FileManager.default.copyItem(at: DefaultDownloadResponse.destinationURL!, to: destinationFileUrl)
////                               do {
////                                    //Show UIActivityViewController to save the downloaded file
////                                    let contents  = try FileManager.default.contentsOfDirectory(at: documentsUrl, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
////                                    for indexx in 0..<contents.count
////                                    {
////                                        if contents[indexx].lastPathComponent == destinationFileUrl.lastPathComponent
////                                        {
////                                            let activityViewController = UIActivityViewController(activityItems: [contents[indexx]], applicationActivities: nil)
////                                            self.present(activityViewController, animated: true, completion: nil)
////                                        }
////                                    }
////                                }
////                                catch (let err) {
////                                   print("error: \(err)")
////                                }
////                           } catch (let writeError) {
////                               print("Error creating a file \(destinationFileUrl) : \(writeError)")
////                                print(writeError.localizedDescription)
////                           }
//                    })
//            }
    }
    
    func DownloadDocumentTypeFile(urlString : String)
    {
        let url = URL(string: urlString)
        // Create destination URL
        let abcd = url!.lastPathComponent.components(separatedBy: "iT@sk$")
        let fileName = ((abcd.count > 1) ? abcd[abcd.count-1] : abcd[0]) as NSString
        //let destinationUrl = documentsDirectoryURL.appendingPathComponent()
        let documentsUrl:URL =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destinationFileUrl = documentsUrl.appendingPathComponent("\(fileName)")

        let task = URLSession.shared.downloadTask(with: URLRequest(url:url!)) { (tempLocalUrl, response, error) in
            if let tempLocalUrl = tempLocalUrl, error == nil {
                // Success
                if let statusCode = (response as? HTTPURLResponse)?.statusCode {
                    print("Successfully downloaded. Status code: \(statusCode)")
                }
                do {
                    try FileManager.default.copyItem(at: tempLocalUrl, to: destinationFileUrl)
                    do {
                        //Show UIActivityViewController to save the downloaded file
                        let contents  = try FileManager.default.contentsOfDirectory(at: documentsUrl, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
                        for indexx in 0..<contents.count {
                            if contents[indexx].lastPathComponent == destinationFileUrl.lastPathComponent {
                                let activityViewController = UIActivityViewController(activityItems: [contents[indexx]], applicationActivities: nil)
                                self.present(activityViewController, animated: true, completion: nil)
                            }
                        }
                    }
                    catch (let err) {
                        print("error: \(err)")
                    }
                } catch (let writeError) {
                    print("Error creating a file \(destinationFileUrl) : \(writeError)")
                }
            } else {
                print("Error took place while downloading a file. Error description: \(error?.localizedDescription ?? "")")
            }
        }
        task.resume()
    }
    
    
    func downloadfile(itemUrl : URL ,completion: @escaping (_ success: Bool,_ fileLocation: URL?, _ message : String) -> Void)
    {
        // then lets create your document folder url
        let documentsDirectoryURL =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
           
        // lets create your destination file url
        let abcd = itemUrl.lastPathComponent.components(separatedBy: "iT@sk$")
        let destinationUrl = documentsDirectoryURL.appendingPathComponent((abcd.count > 1) ? abcd[abcd.count-1] : abcd[0])
           
           // to check if it exists before downloading it
           if FileManager.default.fileExists(atPath: destinationUrl.path) {
               //debugPrint("The file already exists at path")
               completion(true, destinationUrl, "FileExist")
               // if the file doesn't exist
           } else {
               // you can use NSURLSession.sharedSession to download the data asynchronously
            URLSession.shared.downloadTask(with: itemUrl, completionHandler: { (location, response, error) -> Void in
                   guard let tempLocation = location, error == nil else { return }
                   do {
                       // after downloading your file you need to move it to your destination url
                       try FileManager.default.moveItem(at: tempLocation, to: destinationUrl)
                       print("File moved to documents folder")
                       completion(true, destinationUrl, "Moved")
                   } catch let error as NSError {
                       print(error.localizedDescription)
                       completion(false, nil, "Error")
                   }
               }).resume()
           }
    }
    
    func setPageTitle()
    {
        if(self.arDocuments.count > 0)
        {
            self.lblPageTitle.text = "Attachments"
        }
        else
        {
            self.lblPageTitle.text = "No Attachments"
        }
    }
    
    func callDocumentListService()
    {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.document_list_api, parameters: [DocumentListParam.keyProjectTaskId : self.ProjectTaskId]) { (response) in
               
                self.view.isUserInteractionEnabled = true
                self.act_indicator.stopAnimating()
           
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                        print("success")
                        self.arDocuments.removeAll()
                        self.arDocuments.append(contentsOf: response.result[MainResponseCodeConstant.keyDocumentList].arrayValue.compactMap(clsDocument.init))
                        self.tblAttachmentList.reloadData()
                        
                        self.TotalAddedSize = 0.0
                        self.TotalAddedSize = self.arDocuments.map({ Double($0.DocSize) * 0.001 }).reduce(0, +)
                        
                        let arMembers : [String] = response.result[MainResponseCodeConstant.keyMembersList].arrayValue.map({ $0.stringValue })
                         self.lblMembersName.text = arMembers.joined(separator: ",")
                    }
                    else
                    {
                        self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                    self.showMessageAlert(message: response.error!.localizedDescription)
                }
                
                self.setPageTitle()
            }
    }
    
    func DeleteConfirm(alert: UIAlertAction!)
    {
        self.performDeleteAction(indx : self.SelectedIndexForOperations)
    }
    
    func performDeleteAction(indx : Int)
    {
        let alert = UIAlertController(title: "Delete Confirmation", message: "Are you sure to delete this attachment?", preferredStyle: .alert)
                                     
         let YesAction = UIAlertAction(title: "Yes", style: .default, handler:{ (action)in
                                                                     
             let docObj =  self.arDocuments[indx]
           
        //      if(docObj.DocUploadedBy == Int(AppDelegate.sharedDelegate().UserId))
              if(self.type == "project" && self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyDeleteDocument]!.stringValue == PermissionTo.keyCreator)
              {
                  self.showMessageAlert(message: "You are not allowed to delete attachment.")
                  return
              }
              else if(self.type == "project" && self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyDeleteDocument]!.stringValue == PermissionTo.keyCreator)
              {
                  self.showMessageAlert(message: "You are not allowed to delete attachment.")
                  return
              }
              else if(self.type == "task" && self.isCreator == 0)
              {
                   if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyDeleteDocument]!.stringValue == PermissionTo.keyCreator)
                     {
                           self.showMessageAlert(message: "You are not allowed to delete attachment.")
                           return
                     }
                     else if(self.isAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyDeleteDocument]!.stringValue == PermissionTo.keyTaskMembers)
                     {
                           self.showMessageAlert(message: "You are not allowed to delete attachment.")
                           return
                     }
              }
           
              self.view.isUserInteractionEnabled = false
              self.act_indicator.startAnimating()
              NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.remove_document_api, parameters: [RemoveDocumentParam.keyDocumentId : docObj.DocId!]) { (response) in
                   
                    self.view.isUserInteractionEnabled = true
                    self.act_indicator.stopAnimating()
               
                    if (response.error == nil)
                    {
                        if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                        {
                            print("success")
                            
//                              self.arDocuments.remove(at: self.SelectedIndexForOperations)
//                              self.tblAttachmentList.reloadData()
//                              self.setPageTitle()
//                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDocumentCountUpdated), object: nil, userInfo: [PushNotificationKeysConstant.keyAttachmentCount:  self.arDocuments.count, "ProjectTaskId" : self.ProjectTaskId])
                              self.view.makeToast("Attachment Deleted Successfully.")
                        }
                        else
                        {
                            self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                        }
                    }
                    else
                    {
                        self.showMessageAlert(message: response.error!.localizedDescription)
                    }
             }
         })
         alert.addAction(YesAction)
                  
         alert.addAction(UIAlertAction(title: "No", style: .default, handler:{ (action)in
               print("User click Dismiss button")
         }))
           
           DispatchQueue.main.async
           {
               if ( UIDevice.current.model.range(of: "iPad") != nil)
               {
                   alert.popoverPresentationController?.sourceView = self.view
                   alert.popoverPresentationController?.sourceRect = self.view.bounds
                   self.present(alert, animated: true, completion: nil)
               }
               else
               {
                   self.present(alert, animated: true, completion: nil)
               }
           }
    }
    
   func btnRemoveAttachmentClicked(_ sender: Any)
   {
   }
    
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any])
     {
         let mediaType = info[UIImagePickerController.InfoKey.mediaType] as AnyObject
         
         if mediaType as! String == kUTTypeImage as String
         {
             if (info[UIImagePickerController.InfoKey.originalImage] as? UIImage) != nil
             {
                if let asset = info[UIImagePickerController.InfoKey(rawValue: "UIImagePickerControllerPHAsset")] as? PHAsset{
                        if let fileName = asset.value(forKey: "filename") as? String{
                            print(fileName)
                        }
                    }
                  let cImage = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
                  //.fixOrientation()!.resized(withPercentage: 50)!
                   self.CapturedImage = (cImage.scaleAndRotateImages()!.jpegData(compressionQuality:
                  1)!)
                    
                if(self.TotalAddedSize + Double((self.CapturedImage!.count/1000000)) > self.MaxTotalUploadFilesSizeInMB)
                {
                    self.showMessageAlert(message: self.MessageMaximumFileSize)
                }
                else
                {
                    self.TotalAddedSize = self.TotalAddedSize + Double((self.CapturedImage!.count/1000000))
                    self.CallAddDocumentService()
                }
             }
         }
         else if mediaType as! String == kUTTypeMovie as String
         {
             let videoURL = info[UIImagePickerController.InfoKey.mediaURL] as? URL
             print("VIDEO URL: \(videoURL!)")

             let uploadURL = URL.init(fileURLWithPath: "\(NSTemporaryDirectory())\(NSUUID().uuidString).mov")

              self.compressVideo(videoURL, outputURL: uploadURL, handler: {completion  in

                      if completion?.status == .completed {
                          //  selected_Video_compress_Data = Data(contentsOf: uploadURL)
                          do {

                         
                              self.CapturedVideo = uploadURL

                              let dt = try Data(contentsOf: uploadURL)
                              print("File size after compression: \(Double(dt.count / 1048576)) mb")

                              DispatchQueue.main.async {
                                
                                if(self.TotalAddedSize + Double(dt.count/1000000) > self.MaxTotalUploadFilesSizeInMB)
                                {
                                    self.showMessageAlert(message: self.MessageMaximumFileSize)
                                }
                                else
                                {
                                    self.TotalAddedSize = self.TotalAddedSize + Double((dt.count/1000000))
                                    self.CallAddDocumentService()
                                }
                              }

                            }catch{

                          }

                      } else {}

              })
         }

         self.dismiss(animated: true, completion: nil)
     }
     
     func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
         self.dismiss(animated: true, completion: nil)
     }
    
       func CallAddDocumentService()
       {
         
           self.view.isUserInteractionEnabled = false
           self.act_indicator.startAnimating()
           
           let params : [String : Any] = [AddDocumentParam.keyProjectTaskId : "\(self.ProjectTaskId)"]
           var imgParams : [String : Any] = [:]
           var videoParams : [String : Any] = [:]
           var documentParams : [String : Any] = [:]

            if(self.CapturedImage != nil)
            {
               imgParams["Img_\(UUID().uuidString)iT@sk$Image.jpg"] = self.CapturedImage
                self.CapturedImage = nil
            }
         
            for kIndx in 0..<self.SelectedImages.count
            {
                imgParams["Img_\(UUID().uuidString)iT@sk$\(self.SelectedImageNames[kIndx])"] = self.SelectedImages[kIndx]
            }
            self.SelectedImages.removeAll()
            self.SelectedImageNames.removeAll()
        
            if(self.CapturedVideo != nil)
            {
               videoParams["Vid_\(UUID().uuidString)iT@sk$Video.mov"] = self.CapturedVideo
               self.CapturedVideo = nil
            }

            for kIndx in 0..<self.SelectedVideos.count
            {
                videoParams["Vid_\(UUID().uuidString)iT@sk$\(self.SelectedVideoNames[kIndx])"] = self.SelectedVideos[kIndx]
            }
            self.SelectedVideos.removeAll()
            self.SelectedVideoNames.removeAll()

            for kIndx in 0..<self.SelectedDocuments.count
            {
               documentParams["Doc_\(UUID().uuidString)"] = self.SelectedDocuments[kIndx]
            }
            self.SelectedDocuments.removeAll()
           
           // ["testUpload1" : self.CapturedImages[0], "testUpload2" : self.CapturedImages[1]]
           
           NetworkUtilities.shared.makePOSTwithMultipartFormDataRequest(with: API.baseURL + API.add_document_api, fromWhere: "", parameters: params, imageParameters: imgParams, VideoParameters : videoParams, DocumentParameters: documentParams, ImgData: nil, VideoData: nil) { (response) in
           
               self.view.isUserInteractionEnabled = true
               self.act_indicator.stopAnimating()
              
               if (response.error == nil)
               {
                   if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                   {
//                    self.arDocuments.insert(contentsOf: response.result[MainResponseCodeConstant.keyDocumentList].arrayValue.reversed().compactMap(clsDocument.init), at: 0)
//                        //self.arDocuments.append(contentsOf: )
//                        self.tblAttachmentList.reloadData()
//
//                        self.setPageTitle()
//
//                        self.TotalAddedSize = 0.0
//                        self.TotalAddedSize = self.arDocuments.map({ Double($0.DocSize) * 0.001 }).reduce(0, +)
                    
//                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDocumentCountUpdated), object: nil, userInfo: [PushNotificationKeysConstant.keyAttachmentCount : self.arDocuments.count, "ProjectTaskId" : self.ProjectTaskId])
                        self.view.makeToast("Attachment(s) Uploaded Successfully.")
                      
                   }
                   else
                   {
                       self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                   }
               }
               else
               {
                   self.showMessageAlert(message: response.error!.localizedDescription)
                  // self.lblErrorMessage.text = response.error!.localizedDescription
               }
           }
       }
    
    
    func compressVideo(_ inputURL: URL?, outputURL: URL?, handler completion: @escaping (AVAssetExportSession?) -> Void) {
        var urlAsset: AVURLAsset? = nil
        if let inputURL = inputURL {
            urlAsset = AVURLAsset(url: inputURL, options: nil)
        }
        var exportSession: AVAssetExportSession? = nil
        if let urlAsset = urlAsset {
            exportSession = AVAssetExportSession(asset: urlAsset, presetName: AVAssetExportPresetMediumQuality)
        }
        exportSession?.outputURL = outputURL
        exportSession?.outputFileType = .mov
        exportSession?.shouldOptimizeForNetworkUse = true
        exportSession?.exportAsynchronously(completionHandler: {
            print("compress compress sucessfully")
            completion(exportSession)
            print("compress sucessfully")
            if let outputURL = outputURL {
                print("compress outputURL \(outputURL)")
            }

            if exportSession?.status == .completed {
                print("expoet completed")
            }

        })
    }
    
    func dismissPhotoPicker(withPHAssets: [PHAsset])
    {
            // if you want to used phasset.
             self.selectedAssets = withPHAssets
            
            let manager = PHImageManager.default()
            let options = PHImageRequestOptions()
            options.version = .original
            options.isSynchronous = true
            
            var isVideoSelected = false
            self.SelectedAssetsSize = 0.0

            for ast in withPHAssets
            {
                if(ast.mediaType == .image)
                {
                       manager.requestImageData(for: ast, options: options) { data, _, _, _ in
                        //scaleAndRotateImages()!.
                        let fname = ast.value(forKey: "filename") as! String
                        self.SelectedImageNames.append(fname)//.deletingPathExtension
                        self.SelectedImages.append(UIImage(data: data!)!.resized(withMaxVal: 640)!.jpegData(compressionQuality:
                                           1)!)
                        self.SelectedAssetsSize = self.SelectedAssetsSize + Double((data!.count/1000000))
                       }
                }
                else if(ast.mediaType == .video)
                {
                    isVideoSelected = true
                    
                    let options: PHVideoRequestOptions = PHVideoRequestOptions()
                    options.version = .original
                    let fname = ast.value(forKey: "filename") as! String
                   
                    PHImageManager.default().requestAVAsset(forVideo: ast, options: options, resultHandler: {(asset: AVAsset?, audioMix: AVAudioMix?, info: [AnyHashable : Any]?) -> Void in
                       if let urlAsset = asset as? AVURLAsset
                       {
                        
                            let localVideoUrl: URL = urlAsset.url as URL
                                   
                            self.VideoCompressionStatus.append((localVideoUrl, false))
                            
                            let uploadURL = URL.init(fileURLWithPath: "\(NSTemporaryDirectory())\(NSUUID().uuidString).mov")
                        
                                self.compressVideo(localVideoUrl, outputURL: uploadURL, handler: {completion  in

                                    if completion?.status == .completed
                                    {
                                        do {
                                            let fltRes = self.VideoCompressionStatus.enumerated().filter({ $0.element.0 == localVideoUrl }).map({ $0.offset })
                                            self.VideoCompressionStatus[fltRes[0]].1 = true
                                                                                       
                                            self.SelectedVideos.append(uploadURL)
                                            self.SelectedVideoNames.append(fname)//.deletingPathExtension
                                        
                                            let dt = try Data(contentsOf: uploadURL)
                                            self.SelectedAssetsSize = self.SelectedAssetsSize + Double((dt.count/1000000))
                                            print("File size AFTER compression: \(Double(dt.count / 1048576)) mb")
                                           
                                    }catch{}
                                } else {}
                             })
                        } else {}
                   })
                }
            }
        
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
        
            if(isVideoSelected)
            {
                self.CheckVideosAreCompressed()
            }
            else
            {
                  if(self.TotalAddedSize + self.SelectedAssetsSize > self.MaxTotalUploadFilesSizeInMB)
                  {
                      self.showMessageAlert(message: self.MessageMaximumFileSize)
                  }
                  else
                  {
                        self.TotalAddedSize = self.TotalAddedSize + self.SelectedAssetsSize
                        self.CallAddDocumentService()
                  }
            }
        }
    
        @objc func CheckVideosAreCompressed()
        {
            let cnt = self.VideoCompressionStatus.filter({ $0.1 == true })
            if(cnt.count == self.VideoCompressionStatus.count && self.VideoCompressionStatus.count>0)
            {
                 if(self.TotalAddedSize + self.SelectedAssetsSize > self.MaxTotalUploadFilesSizeInMB)
                 {
                     self.showMessageAlert(message: self.MessageMaximumFileSize)
                 }
                 else
                 {
                       self.TotalAddedSize = self.TotalAddedSize + SelectedAssetsSize
                       self.VideoCompressionStatus.removeAll()
                       self.CallAddDocumentService()
                 }
            }
            else
            {
                self.perform(#selector(CheckVideosAreCompressed), with: nil, afterDelay: 1)
            }
        }

        func photoPickerDidCancel() {
            // cancel
        }

        func dismissComplete() {
            // picker dismiss completion
        }
        
        func didExceedMaximumNumberOfSelection(picker: TLPhotosPickerViewController) {
            let alert = UIAlertController(title: "Selection Limit", message: self.MessageMaximumAttachments, preferredStyle: .alert)
            //"You can select only upto 5 medias."
            alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))
            picker.present(alert, animated: true, completion: nil)
            //self.showMessageAlert("Selection Limit", message: "You can select only upto 5 medias.")
        }
    
    public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL])
    {
         guard let myURL = urls.first else {
             return
         }
         print("import result : \(myURL)")
         dismiss(animated: true, completion: nil)
        
        if(self.arDocuments.count + urls.count > self.maximumAllowedAttachments)
        {
               self.showMessageAlert(message: self.MessageMaximumAttachments)
               return
        }
      
        var docsSize = 0.0
         for kIdx in 0..<urls.count
         {
              do {
                      let dt = try Data(contentsOf: urls[kIdx])
                      docsSize = docsSize + Double((dt.count/1000000))
              }
              catch{}
         }
        
        if((self.TotalAddedSize + docsSize) > self.MaxTotalUploadFilesSizeInMB)
         {
             self.showMessageAlert(message: self.MessageMaximumFileSize)
         }
         else
         {
             self.SelectedDocuments.append(contentsOf: urls)
             self.CallAddDocumentService()
         }
     }
     
     func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
         print("view was cancelled")
         dismiss(animated: true, completion: nil)
     }
    
    
   //MARK:- QLPreviewController Datasource
    
   func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
       return 1
   }
   
   func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
       
       return self.previewItem as QLPreviewItem
   }

}
