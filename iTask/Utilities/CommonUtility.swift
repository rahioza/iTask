//
//  CommonUtility.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-13.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import AVFoundation

class CommonUtility: NSObject
{
     static let shared = CommonUtility()
    
    func setStatusBarAppearance()
    {
        if #available(iOS 13.0, *)
        {
            let tag = 184824
////             if let statusBar = UIApplication.shared.keyWindow?.viewWithTag(tag) {
////                statusBar.backgroundColor = UIColor.ColorCodes.statusbar
////             } else {
//                 let statusBarView = UIView(frame: UIApplication.shared.statusBarFrame)
//                 statusBarView.tag = tag
//
//                 UIApplication.shared.keyWindow?.addSubview(statusBarView)
//                 statusBarView.backgroundColor = UIColor.ColorCodes.statusbar
////             }
            let window = UIApplication.shared.windows.first
            let topPadding = window?.safeAreaInsets.top
            let statusBarView = UIView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: topPadding ?? 0.0))
            statusBarView.tag = tag
            
            UIApplication.shared.keyWindow?.addSubview(statusBarView)
            statusBarView.backgroundColor = UIColor.ColorCodes.statusbar
        }
        else
        {
              if let statusBar = UIApplication.shared.value(forKeyPath: "statusBarWindow.statusBar") as? UIView
              {
                   statusBar.backgroundColor = UIColor.ColorCodes.statusbar
              }
        }
    }
    
    func setUserId(str : String)
    {
        
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserId)
        UserDefaults.standard.synchronize()
    }
    
    func getUserId() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyUserId) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject:  "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserId)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyUserId) as? Data
        let decodedData =  try? (NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as! String)
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setUserEmail(str : String)
    {
        
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserEmail)
        UserDefaults.standard.synchronize()
    }
    
    func getUserEmail() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyUserEmail) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject:  "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserEmail)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyUserEmail) as? Data
        let decodedData =  try? (NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as! String)
        return decodedData!
    }
    
    func setUserTimeZone(str : String)
    {
        
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserTimeZone)
        UserDefaults.standard.synchronize()
    }
    
    func getUserTimeZone() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyUserTimeZone) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject:  "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserTimeZone)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyUserTimeZone) as? Data
        let decodedData =  try? (NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as! String)
        return decodedData!
    }
  
    func setAPIToken(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAPIToken)
        UserDefaults.standard.synchronize()
    }
    
    func getAPIToken() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyAPIToken) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAPIToken)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyAPIToken) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func showErrorAlertOnWindow(_ title: String = "Error", message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action) in
        }))
        
        DispatchQueue.main.async {
            AppDelegate.sharedDelegate().window?.rootViewController?.present(alert, animated: true, completion: nil)
        }
    }
    
    func generateVideoThumb(url : URL) -> CGImage?
    {
         let asset = AVAsset(url: url)
         let imageGenerator = AVAssetImageGenerator(asset: asset)
         imageGenerator.appliesPreferredTrackTransform = true
         let time = CMTimeMake(value: 0, timescale: 1)
        do {
            return try imageGenerator.copyCGImage(at: time, actualTime: nil)
        }catch{ return nil}
    }
    
     func setAPNsDeviceToken(str : String)
     {
          let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
          UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAPNsDeviceToken)
          UserDefaults.standard.synchronize()
     }
      
     func getAPNsDeviceToken() -> String
     {
          if UserDefaults.standard.object(forKey: UserDefaultKey.keyAPNsDeviceToken) == nil{
              let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
              UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAPNsDeviceToken)
              UserDefaults.standard.synchronize()
          }
          let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyAPNsDeviceToken) as? Data
          let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
              //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
          return decodedData!
     }
    
}
