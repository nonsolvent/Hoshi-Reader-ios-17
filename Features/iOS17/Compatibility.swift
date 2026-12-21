//
//  Compatibility.swift
//  Hoshi Reader
//
//  Copyright © 2026 Manhhao.
//  SPDX-License-Identifier: GPL-3.0-or-later
//

import SwiftUI

/// Wrappers for the APIs newer than iOS 17. On iOS 18+ each one makes exactly the call it replaces.
extension View {
    /// Zoom transition; iOS 17 keeps the default full-screen cover transition.
    @ViewBuilder
    func zoomTransition(sourceID: Int, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            navigationTransition(.zoom(sourceID: sourceID, in: namespace))
        } else {
            self
        }
    }
    
    @ViewBuilder
    func zoomTransitionSource(id: Int, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            matchedTransitionSource(id: id, in: namespace)
        } else {
            self
        }
    }
    
    @ViewBuilder
    func clearNavigationContainerBackground() -> some View {
        if #available(iOS 18.0, *) {
            containerBackground(.clear, for: .navigation)
        } else {
            self
        }
    }
    
    @ViewBuilder
    func searchFocusedIfAvailable(_ binding: FocusState<Bool>.Binding) -> some View {
        if #available(iOS 18.0, *) {
            searchFocused(binding)
        } else {
            self
        }
    }
    
    /// Custom sheet size; on iOS 17 the sheet's own detents apply.
    @ViewBuilder
    func readerSheetSizing(container: CGSize) -> some View {
        if #available(iOS 18.0, *) {
            presentationSizing(ReaderSheetSizing(container: container))
        } else {
            self
        }
    }
    
    /// `onGeometryChange` with both the old and new value.
    func onGeometryChangeWithOld<T: Equatable & Sendable>(
        for type: T.Type,
        of transform: @escaping @Sendable (GeometryProxy) -> T,
        action: @escaping (T, T) -> Void
    ) -> some View {
        modifier(GeometryChangeWithOld(transform: transform, action: action))
    }
    
    /// Reports when a paging scroll view starts or stops, and the value for the page it rests on.
    /// iOS 17 has neither callback; its caller follows the scroll position binding instead.
    @ViewBuilder
    func pageSettleTracking<T: Equatable>(
        idleChanged: @escaping (Bool) -> Void,
        page: @escaping (_ offset: CGFloat, _ width: CGFloat) -> T?,
        pageChanged: @escaping (T?) -> Void
    ) -> some View {
        if #available(iOS 18.0, *) {
            onScrollPhaseChange { _, phase in
                idleChanged(phase == .idle)
            }
            .onScrollGeometryChange(for: T?.self) { geometry in
                page(geometry.contentOffset.x + geometry.contentInsets.leading, geometry.containerSize.width)
            } action: { _, value in
                pageChanged(value)
            }
        } else {
            self
        }
    }
}

private struct GeometryChangeWithOld<T: Equatable & Sendable>: ViewModifier {
    let transform: @Sendable (GeometryProxy) -> T
    let action: (T, T) -> Void
    @State private var last: T?
    
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onGeometryChange(for: T.self, of: transform, action: action)
        } else {
            content.onGeometryChange(for: T.self, of: transform) { new in
                // The first report has no earlier value, so it is passed as both.
                let old = last ?? new
                last = new
                action(old, new)
            }
        }
    }
}
