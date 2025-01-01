//
//  SettingsVC.swift
//  iTask
//
//  Created by Intelli on 2020-01-29.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class SettingsVC: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var tblSettingOptions: UITableView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!

    var arSettingsOptions : [String] = []

    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.tblSettingOptions.register(UINib(nibName: "MainSettingsListTblCell", bundle: nil), forCellReuseIdentifier: "MainSettingsListTblCell")
        
        self.arSettingsOptions.append("Account")
        self.arSettingsOptions.append("General")
        self.arSettingsOptions.append("Logout")
        self.arSettingsOptions.append("Delete Account")
        
        NotificationCenter.default.addObserver(self, selector: #selector(AccountDetailsUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAccountDetailsUpdated), object: nil)
        // Do any additional setup after loading the view.
    }

    @IBAction func btnBack_Clicked(_ sender: Any)
    {
          self.navigationController?.popViewController(animated: false)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arSettingsOptions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MainSettingsListTblCell", for: indexPath) as! MainSettingsListTblCell
        cell.selectionStyle = .none
        cell.lblTitle.text = self.arSettingsOptions[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(indexPath.row == 0)
        {
            let EditVC = StoryBoardConstant.SETTINGS_STORYBOARD.instantiateViewController(withIdentifier: "EditAccountVC")
            self.navigationController?.pushViewController(EditVC, animated: false)
        }
        else if(indexPath.row == 1)
        {
            let generalVC = StoryBoardConstant.SETTINGS_STORYBOARD.instantiateViewController(withIdentifier: "GeneralSettingVC")
            self.navigationController?.pushViewController(generalVC, animated: false)
        }
        else if(indexPath.row == 2)
        {
            AppDelegate.sharedDelegate().CallUpdateUserToken(deviceToken : "", oldToken : AppDelegate.sharedDelegate().deviceToken)
            self.PerformLogoutOperations()
        }
        else if(indexPath.row == 3)
        {
            
            let alert = UIAlertController(title: "Delete Confirmation", message: "Are you sure you want to delete account?", preferredStyle: .alert)
                  alert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { (action) in
                    
                    self.view.isUserInteractionEnabled = false
                    self.act_indicator.startAnimating()
                     
                    NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.delete_account_api, parameters: nil) { (response) in
                    
                        self.view.isUserInteractionEnabled = true
                        self.act_indicator.stopAnimating()
                      
                        if (response.error == nil)
                        {
                            if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                            {
                                self.PerformLogoutOperations()
                                AppDelegate.sharedDelegate().window!.makeToast("Account Deleted Successfully.")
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
                    
                    
                   }))
                  alert.addAction(UIAlertAction(title: "No", style: .default, handler: { (action) in
                  }))

                  DispatchQueue.main.async
                  {
                      if(UIDevice.current.model.range(of: "iPad") != nil)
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
    
    func PerformLogoutOperations()
    {
        AppDelegate.sharedDelegate().UserEmail = ""
        CommonUtility.shared.setUserEmail(str: "")
        AppDelegate.sharedDelegate().UserId = ""
        CommonUtility.shared.setUserId(str: "")
        CommonUtility.shared.setAPIToken(str: "")
        CommonUtility.shared.setUserTimeZone(str: "")
        AppDelegate.sharedDelegate().setAppRoot()
       
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
    
    @objc func AccountDetailsUpdated(notification : NSNotification)
    {
         self.view.makeToast("Account Details Updated Successfully.")
    }
}
