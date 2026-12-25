import SwiftUI

/// The two people at the table.
public enum FaceToFaceSeat: Hashable, Sendable, CaseIterable {
    /// The person holding the device: the bottom half, or the right half when the halves are side by side.
    case near
    /// The person across from them.
    case far

    /// The other seat, handy for passing a turn.
    public var other: FaceToFaceSeat { self == .near ? .far : .near }
}

/// Which way the far half is turned.
public enum FaceToFaceFacing: Hashable, Sendable {
    /// Turned toward the person across while the device lies flat. Upright on both halves while it
    /// is partially folded, because then one half stands up and faces a single side of the table.
    case automatic
    /// Always turned toward the person across.
    case opposite
    /// Never turned, for two people sitting side by side.
    case shared
}

extension EnvironmentValues {
    /// The seat a view belongs to, or nil outside a ``FaceToFaceView``.
    @Entry public var faceToFaceSeat: FaceToFaceSeat?

    /// True while the two halves are turned toward opposite sides.
    @Entry public var isFaceToFace: Bool = false
}
