//
//  PhoneContactListingTblCell.swift
//  iTask
//
//  Created by Intelli on 2019-10-10.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class PhoneContactListingTblCell: UITableViewCell {

    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var imgIcon: UIImageView!
    @IBOutlet weak var btnSelection: UIButton!
    @IBOutlet weak var cns_btnSelectWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_iconHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_TitleLeftMargin: NSLayoutConstraint!
    @IBOutlet weak var cns_IconLeftMargin: NSLayoutConstraint!
    @IBOutlet weak var vw_seperator: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.imgIcon.layer.cornerRadius = self.imgIcon.frame.size.width/2
        self.imgIcon.layer.borderColor = UIColor.lightGray.cgColor
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
