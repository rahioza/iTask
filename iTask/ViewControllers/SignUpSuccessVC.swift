//
//  SignUpSuccessVC.swift
//  iTask
//
//  Created by Intelli on 2019-09-27.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class SignUpSuccessVC: UIViewController {

    @IBOutlet weak var btncontinue: UIButton!
    @IBOutlet weak var cns_leftToView: NSLayoutConstraint!
    @IBOutlet weak var cns_txtHeight: NSLayoutConstraint!
    @IBOutlet weak var vw_bg: UIView!
    @IBOutlet weak var vw_ipad_bg: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_leftToView.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = 70
        }
        else
        {
            self.cns_leftToView.constant = (27*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = (35*UIScreen.main.bounds.size.width)/320
        }
        
        
        self.btncontinue.layer.cornerRadius = self.cns_txtHeight.constant/2
        
        // Do any additional setup after loading the view.
    }
    
    
    @IBAction func btnContinue_Clicked(_ sender: Any)
    {
        AppDelegate.sharedDelegate().setAppRoot()
    }
    override func viewDidLayoutSubviews() {
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.vw_bg.isHidden = true
            self.vw_ipad_bg.layer.cornerRadius = self.vw_ipad_bg.frame.size.height/2
        }
        else
        {
            self.vw_bg.layer.cornerRadius = self.vw_bg.frame.size.height/2
            self.vw_ipad_bg.isHidden = true
        }
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
