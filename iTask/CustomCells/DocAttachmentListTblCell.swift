//
//  DocAttachmentListTblCell.swift
//  iTask
//
//  Created by Intelli on 2019-12-09.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class DocAttachmentListTblCell: UITableViewCell {
    
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var vw_border: UIView!
    @IBOutlet weak var btn_remove: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.vw_border.layer.cornerRadius = 5
        self.vw_border.layer.borderWidth = 1
        self.vw_border.layer.borderColor = UIColor.ColorCodes.txtaddTaskColor.cgColor
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
