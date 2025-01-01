//
//  NotificationListVC.swift
//  iTask
//
//  Created by Intelli on 2020-01-28.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import SDWebImage

class NotificationListVC: UIViewController, UITableViewDelegate, UITableViewDataSource{

    @IBOutlet weak var tblNotificationList: UITableView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var arNotifications : [clsNotification] = []
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.tblNotificationList.register(UINib(nibName: "NotificationListTblCell", bundle: nil), forCellReuseIdentifier: "NotificationListTblCell")
        self.CallNotificationListService()
        
        NotificationCenter.default.addObserver(self, selector: #selector(CallNotificationListService), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateNotificationList), object: nil)
        
//        self.arNotiText.append("Small Text here")
//        self.arNotiText.append("Small Text here that accoodats in may be 2 lines.")
//        self.arNotiText.append("Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's ")

        // Do any additional setup after loading the view.
    }

    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRefreshNotificationCount), object: nil, userInfo: nil)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arNotifications.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NotificationListTblCell", for: indexPath) as! NotificationListTblCell
        cell.selectionStyle = .none
        
        let objNoti = self.arNotifications[indexPath.row]
        cell.lblNotificationTitle.text = objNoti.keyNotificationTitle
        cell.lblNotificationDetails.text = objNoti.keyNotificationDetails
        cell.lblDaysAgo.text = objNoti.keyNotificationTime
        cell.imgProfilePic!.sd_setImage(with: URL(string: objNoti.keyUserPicUrl)!, placeholderImage: nil, options: .refreshCached, completed: nil)
        
        if(objNoti.keyNotificationIsRead == 0)
        {
            cell.contentView.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
        }
        else
        {
            cell.contentView.backgroundColor = UIColor.clear
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let objNoti = self.arNotifications[indexPath.row]
        self.MarkNotificationAsRead(selectedIndex: indexPath.row)
        if(objNoti.keyNotificationType == PushNotificationKeysConstant.keyMemberRemoved)
        {
            self.showMessageAlert(message: "Project Not Found.")
        }
        else if(objNoti.keyNotificationType == PushNotificationKeysConstant.keyTypeTaskCompleted)
        {
             let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC //CompletedTasksListVC
             vc.PrjName = objNoti.keyProjectTaskName
             vc.PrjId = objNoti.keyProjectTaskId
             vc.ListFor = "Projects"
             vc.status = objNoti.keyProjectStatus
             vc.NeedToShowCompletedTask = true
             self.navigationController!.pushViewController(vc, animated: false)
        }
        else if(objNoti.keyType == PushNotificationKeysConstant.keySubTypeProject || objNoti.keyType == PushNotificationKeysConstant.keySubTypeTask)
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
            vc.PrjName = objNoti.keyProjectTaskName
            vc.PrjId = objNoti.keyProjectTaskId
            vc.ListFor = "Projects"
            vc.status = objNoti.keyProjectStatus
            self.navigationController!.pushViewController(vc, animated: false)
        }
        else
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "CommentListVC") as! CommentListVC
            vc.PrjName = objNoti.keyProjectTaskName
            vc.ProjectTaskId = objNoti.keyProjectTaskId
            self.navigationController?.pushViewController(vc, animated: false)
        }
    }
    
    @objc func CallNotificationListService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.list_notification_api, parameters: nil) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    self.arNotifications.removeAll()
                    self.arNotifications.append(contentsOf: response.result[MainResponseCodeConstant.keyNotificationList].arrayValue.compactMap(clsNotification.init))
                    self.tblNotificationList.reloadData()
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
    }
    
    func MarkNotificationAsRead(selectedIndex : Int)
    {
         let objNoti = self.arNotifications[selectedIndex]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.mark_notification_api, parameters: [MarkNotificationKey.keyNotificationId : objNoti.keyNotificaitonId!]) { (response) in
          
//              self.view.isUserInteractionEnabled = true
//              self.act_indicator.stopAnimating()
            
              if (response.error == nil)
              {
                  if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                  {
                        objNoti.keyNotificationIsRead = 1
                        self.tblNotificationList.reloadRows(at: [IndexPath(row: selectedIndex, section: 0)], with: .none)
                  }
                  else
                  {
                     // self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                  }
              }
              else
              {
                   //self.showMessageAlert(message: response.error!.localizedDescription)
              }
          }
    }

}


