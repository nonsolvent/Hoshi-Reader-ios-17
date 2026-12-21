//
//  MenuShadowHider.swift
//  Hoshi Reader
//
//  Copyright © 2026 Manhhao.
//  SPDX-License-Identifier: GPL-3.0-or-later
//

import UIKit

/// Hides the shadow of the next pull-down menu (and of its submenus) until that menu is dismissed.
/// UIKit has no API for this, so it looks for the private shadow view; if that changes, the shadow just stays.
@MainActor
final class MenuShadowHider: NSObject {
    private var link: CADisplayLink?
    private var menuSeen = false
    private var framesWaited = 0
    
    func start() {
        stop()
        menuSeen = false
        framesWaited = 0
        link = CADisplayLink(target: self, selector: #selector(tick))
        link?.add(to: .main, forMode: .common)
    }
    
    private func stop() {
        link?.invalidate()
        link = nil
    }
    
    @objc private func tick() {
        let menus = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .flatMap(\.subviews)
            .filter { String(describing: type(of: $0)) == "_UIContextMenuContainerView" }
        menus.forEach(hideShadows(in:))
        
        framesWaited += 1
        menuSeen = menuSeen || !menus.isEmpty
        if menus.isEmpty && (menuSeen || framesWaited > 60) {
            stop()
        }
    }
    
    private func hideShadows(in view: UIView) {
        if String(describing: type(of: view)) == "_UICutoutShadowView" {
            view.isHidden = true
        }
        view.subviews.forEach(hideShadows(in:))
    }
}
