//
//  NotificationListTblCell.swift
//  iTask
//
//  Created by Intelli on 2020-01-28.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class NotificationListTblCell: UITableViewCell{
    
    @IBOutlet weak var imgProfilePic: UIImageView!
    @IBOutlet weak var lblDaysAgo: UILabel!
    @IBOutlet weak var lblNotificationTitle: UILabel!
    @IBOutlet weak var lblNotificationDetails: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.imgProfilePic.layer.cornerRadius = self.imgProfilePic.frame.size.width/2
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
