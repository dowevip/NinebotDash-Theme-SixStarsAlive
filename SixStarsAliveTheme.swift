// Copyright (c) 2026 dowevip
// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).

import Foundation

// @ninebot-theme
// id: sixstars_alive
// name: SIX STARS ALIVE
// shortTag: 落日街头
// subtitle: 迈阿密落日 · 游戏 HUD · 六星通缉
// author: dowevip
// authorUrl: https://github.com/dowevip
// appearance: dark
// brands: all
// screens: all
// tags: racing, navigation
// entry: drawSixStarsAliveTheme
// nitroEntry: drawSixStarsAliveNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: true
// usesGear: true


private func sixCream() -> DashColor {
    return rgba(249.0, 237.0, 212.0)
}

private func sixText(canvas: DashCanvas, text: String, x: Double, y: Double, size: Double, span: Double, color: DashColor) {
    let fitted = dMin(size, span / (0.68 * toDouble(iMax(1, strLen(text))) + 0.12))
    canvas.drawText(text: text, x: x, y: y, size: fitted, weight: DashFontWeight.heavy, color: color, align: DashTextAlign.left, monoDigits: true, skew: 0.16)
}

private func sixSlash(canvas: DashCanvas, x: Double, y: Double, length: Double) {
    canvas.drawLine(x1: x + length * 0.38, y1: y, x2: x, y2: y + length, color: rgba(249.0, 237.0, 212.0, 0.64), width: 1.65, cap: DashLineCap.butt)
}

private func sixCell(canvas: DashCanvas, x: Double, y: Double, width: Double, height: Double, lean: Double, fraction: Double, ink: DashColor, empty: DashColor) {
    let cell = DashPath()
    cell.moveTo(x + lean, y)
    cell.lineTo(x + lean + width, y)
    cell.lineTo(x + width, y + height)
    cell.lineTo(x, y + height)
    cell.close()
    canvas.fillPath(path: cell, color: empty)
    if fraction > 0.0 {
        let active = DashPath()
        active.moveTo(x + lean, y)
        active.lineTo(x + lean + width * fraction, y)
        active.lineTo(x + width * fraction, y + height)
        active.lineTo(x, y + height)
        active.close()
        canvas.fillPath(path: active, color: ink)
    }
}

private func sixSpeed(canvas: DashCanvas, kmh: Double) {
    let speed = iMax(0, roundInt(kmh))
    let count = strLen("\(speed)")
    let naturalWidth = 222.0 + 188.0 * toDouble(count - 1)
    let availableWidth = count > 2 ? 392.0 : 410.0
    let scale = dMin(1.0, availableWidth / naturalWidth)
    let start = 440.0 - naturalWidth * scale * 0.5
    var remaining = speed
    for i in 0..<count {
        canvas.save()
        canvas.translate(dx: start + 188.0 * scale * toDouble(count - i - 1), dy: 440.0 - 163.0 * scale)
        canvas.scale(sx: scale, sy: scale)
        sixDigit(canvas: canvas, digit: remaining % 10)
        canvas.restore()
        remaining = remaining / 10
    }
    sixSpeedTrim(canvas: canvas)
}

private func sixPowerTint(_ index: Int) -> DashColor {
    if index < 2 {
        return rgba(255.0, 57.0, 121.0)
    }
    if index == 2 {
        return rgba(255.0, 66.0, 123.0)
    }
    if index == 3 {
        return rgba(255.0, 84.0, 127.0)
    }
    if index == 4 {
        return rgba(255.0, 127.0, 142.0)
    }
    return rgba(255.0, 156.0, 175.0)
}

private func sixLoad(canvas: DashCanvas, ctx: DashThemeContext, iconAspect: Double) {
    let dark = rgba(75.0, 32.0, 85.0)
    let hasBattery = ctx.battery.percent != nil
    if let percent = ctx.battery.percent {
        sixIconBattery(canvas: canvas, x: 27.0, y: 454.0, size: 40.0, iconAspect: iconAspect)
        sixBatteryOutline(canvas: canvas)
        for i in 0..<6 {
            let cell = dClamp(toDouble(percent) * 0.06 - toDouble(i), 0.0, 1.0)
            sixCell(canvas: canvas, x: 87.0 + 23.0 * toDouble(i), y: 466.0, width: 19.0, height: 20.0, lean: 10.0, fraction: cell, ink: rgba(255.0, 56.0, 120.0), empty: dark)
        }
        sixText(canvas: canvas, text: ctx.battery.percentText, x: 257.0, y: 475.0, size: 38.0, span: 132.0, color: sixCream())
    }

    let phone = ctx.s.telemetrySource == TelemetrySource.gpsIMU && !ctx.signals.hasBLEMode
    var label = ""
    var fraction = 0.0
    var reverse = false
    if let watts = ctx.power.watts {
        label = "\(roundInt(watts)) W"
        reverse = watts < 0.0
        fraction = reverse ? ctx.fx.loadRegenFrac : ctx.fx.loadOutFrac
    } else if phone {
        label = "\(fmtSigned2(ctx.s.longitudinalG)) G"
        reverse = ctx.s.longitudinalG < 0.0
        fraction = dClamp(dAbs(ctx.s.longitudinalG) / 0.7, 0.0, 1.0)
    }
    guard label != "" else { return }

    if hasBattery {
        sixSlash(canvas: canvas, x: 392.0, y: 464.0, length: 28.0)
    }
    let x = hasBattery ? 446.0 : 237.0
    let barX = hasBattery ? 648.0 : 494.0
    let originalX: [Double] = [648.0, 686.0, 723.0, 757.0, 789.0, 826.0, 864.0]
    let originalWidth: [Double] = [34.0, 33.0, 32.0, 31.0, 33.0, 33.0, 34.0]
    let regen = rgba(191.0, 157.0, 255.0)
    if ctx.power.watts == nil && phone {
        sixIconAcceleration(canvas: canvas, x: x, y: 454.0, size: 39.0, iconAspect: iconAspect)
    } else {
        sixIconPower(canvas: canvas, x: x, y: 454.0, size: 39.0, iconAspect: iconAspect)
    }
    sixText(canvas: canvas, text: label, x: x + 53.0, y: 476.0, size: 38.0, span: barX - x - 63.0, color: reverse ? regen : sixCream())
    for i in 0..<7 {
        let cell = dClamp(fraction * 7.0 - toDouble(i), 0.0, 1.0)
        let segmentX = hasBattery ? originalX[i] : barX + 55.0 * toDouble(i)
        let segmentW = hasBattery ? originalWidth[i] : 52.0
        sixCell(canvas: canvas, x: segmentX, y: 469.3, width: segmentW, height: 21.7, lean: 12.0, fraction: cell, ink: reverse ? regen : sixPowerTint(i), empty: dark)
    }
}

private func sixWheel(canvas: DashCanvas, tag: String, x: Double, pressure: Double?, temperature: Double?, width: Double) {
    guard pressure != nil || temperature != nil else { return }
    let p = pressure ?? 2.4
    let t = temperature ?? 25.0
    // Match the shared TPMS widget's alert thresholds. Its severity helper is private.
    let danger = p < 1.55 || p > 3.35 || t >= 62.0
    let warn = p < 1.85 || p > 3.10 || t >= 52.0
    let ink = danger ? rgba(255.0, 95.0, 112.0) : (warn ? rgba(255.0, 177.0, 78.0) : sixCream())
    sixText(canvas: canvas, text: tag, x: x, y: 546.0, size: 16.0, span: 17.0, color: ink)
    if let value = pressure {
        sixText(canvas: canvas, text: fmt1(value), x: x + 17.0, y: 546.0, size: 22.0, span: 48.0, color: ink)
    }
    if let value = temperature {
        let offset = pressure != nil ? 64.0 : 17.0
        sixText(canvas: canvas, text: "\(roundInt(value))°C", x: x + offset, y: 547.0, size: 16.0, span: width - offset, color: ink)
    }
}

private func sixPeakSpeed(canvas: DashCanvas, maxSpeedKmh: Double) {
    guard maxSpeedKmh > 0.0 else { return }
    let text = fmt0(maxSpeedKmh)
    let ink = sixCream()
    sixText(canvas: canvas, text: "本次最高车速", x: 27.0, y: 365.0, size: 21.0, span: 181.0, color: withAlpha(ink, 0.78))
    sixText(canvas: canvas, text: text, x: 27.0, y: 405.0, size: 46.0, span: 105.0, color: ink)
    let unitX = 34.0 + toDouble(strLen(text)) * 30.0
    sixText(canvas: canvas, text: "km/h", x: unitX, y: 410.0, size: 21.0, span: 65.0, color: ink)
}

private func sixFooter(canvas: DashCanvas, ctx: DashThemeContext, iconAspect: Double) {
    let ink = sixCream()
    canvas.drawLine(x1: 17.0, y1: 510.5, x2: 990.0, y2: 510.5, color: ink, width: 1.8, cap: DashLineCap.butt)
    if let voltage = ctx.battery.voltageText {
        sixIconVoltage(canvas: canvas, x: 16.0, y: 529.0, size: 32.0, iconAspect: iconAspect)
        sixText(canvas: canvas, text: voltage, x: 57.0, y: 545.0, size: 27.0, span: 86.0, color: ink)
        sixSlash(canvas: canvas, x: 148.0, y: 531.0, length: 28.0)
    }
    let rangeLabel: String
    let rangeValue: String
    if let range = ctx.s.vehicleRangeKm {
        rangeLabel = "续航"
        rangeValue = "\(fmt1(dMax(0.0, range))) km"
    } else if ctx.signals.hasBLEMode {
        // Like Hyperdrive's main telemetry slot, keep the BLE metric during gaps.
        rangeLabel = "续航"
        rangeValue = "--"
    } else {
        rangeLabel = "均速"
        rangeValue = "\(fmt1(dMax(0.0, ctx.s.avgSpeedKmh))) km/h"
    }
    sixIconRange(canvas: canvas, x: 173.0, y: 529.0, size: 32.0, iconAspect: iconAspect)
    sixText(canvas: canvas, text: rangeLabel, x: 214.0, y: 531.0, size: 15.0, span: 82.0, color: ink)
    sixText(canvas: canvas, text: rangeValue, x: 214.0, y: 551.0, size: 25.0, span: 82.0, color: ink)
    sixSlash(canvas: canvas, x: 296.0, y: 531.0, length: 28.0)
    if ctx.signals.hasVehicleGear {
        sixGearCut(canvas: canvas, pulse: ctx.fx.gearShiftPulse)
        let gear = aliveResolvedGearLabel(ctx.effectiveGear, s: ctx.s)
        let gearSize = dMin(35.0, 49.0 / (0.69 * toDouble(iMax(1, strLen(gear)))))
        canvas.drawText(text: gear, x: 354.0, y: 546.0, size: gearSize, weight: DashFontWeight.heavy, color: rgba(27.0, 13.0, 32.0), align: DashTextAlign.center, monoDigits: true, skew: 0.19)
        sixSlash(canvas: canvas, x: 406.0, y: 531.0, length: 28.0)
    }
    let tires = ctx.s.tirePressure
    if tires.hasSamples {
        sixIconTire(canvas: canvas, x: 428.0, y: 529.0, size: 33.0, iconAspect: iconAspect)
        sixWheel(canvas: canvas, tag: "F", x: 466.0, pressure: tires.frontPressureBar, temperature: tires.frontTemperatureC, width: 106.0)
        sixSlash(canvas: canvas, x: 574.0, y: 531.0, length: 28.0)
        sixWheel(canvas: canvas, tag: "R", x: 590.0, pressure: tires.rearPressureBar, temperature: tires.rearTemperatureC, width: 107.0)
        sixSlash(canvas: canvas, x: 701.0, y: 531.0, length: 28.0)
    }
    sixIconTrip(canvas: canvas, x: 724.0, y: 529.0, size: 32.0, iconAspect: iconAspect)
    sixText(canvas: canvas, text: "本次", x: 766.0, y: 531.0, size: 15.0, span: 93.0, color: ink)
    sixText(canvas: canvas, text: "\(fmt1(ctx.s.displayedTripDistanceKm)) km", x: 766.0, y: 551.0, size: 25.0, span: 93.0, color: ink)
    sixSlash(canvas: canvas, x: 862.0, y: 531.0, length: 28.0)
    sixIconClock(canvas: canvas, x: 882.0, y: 529.0, size: 32.0, iconAspect: iconAspect)
    sixText(canvas: canvas, text: snapshotClockText(ctx.s), x: 923.0, y: 545.0, size: 27.0, span: 76.0, color: ink)
}

private let aliveWipeDuration: Double = 0.4

// The mutable instance belongs to this FluxVM module.
private final class AliveMotion {
    var coastPortrait: Double = 0.0
    var district: Double = 0.0
    var midnight: Double = 0.0
    var navShift: Double = 0.0
    var scene: Int = 0
    var previousScene: Int = 0
    var sceneAge: Double = aliveWipeDuration
    var paneScenes: [Int] = [0]
    var paneEnds: [Double] = [1.0]
    var boostTime: Double = 0.0
    var boostDuration: Double = 0.0
    var boostAlpha: Double = 0.0
    var boostReady: Bool = false
    var mk2GearSession: Bool = false
}

private let aliveMotion = AliveMotion()

private func aliveWipeProgress(_ age: Double) -> Double {
    return smoothstep(dClamp(age / aliveWipeDuration, 0.0, 1.0))
}

// A new shift begins over the visible panes of the interrupted shift.
// Keep only uncovered panes, with a fixed maximum for the sandbox.
private func aliveRetainPanes() {
    let edge = aliveWipeProgress(aliveMotion.sceneAge)
    let oldScenes = aliveMotion.paneScenes
    let oldEnds = aliveMotion.paneEnds
    var scenes: [Int] = []
    var ends: [Double] = []
    if edge > 0.0001 {
        scenes.append(aliveMotion.scene)
        ends.append(edge)
    }
    for i in 0..<oldScenes.count {
        if oldEnds[i] > edge && scenes.count < 5 {
            scenes.append(oldScenes[i])
            ends.append(oldEnds[i])
        }
    }
    if ends.count > 0 && ends[ends.count - 1] < 1.0 {
        ends[ends.count - 1] = 1.0
    }
    aliveMotion.paneScenes = scenes
    aliveMotion.paneEnds = ends
}

private func aliveUpdate(ctx: DashThemeContext, scene: Int, coastalGear: Bool) {
    let dt = dClamp(ctx.fx.dt, 0.0, 0.12)
    let portrait = coastalGear ? 1.0 : 0.0
    let district = scene == 3 ? 1.0 : 0.0
    let midnight = scene == 5 ? 1.0 : 0.0
    let ignition = ctx.signals.isNitroActive
    let delay = ctx.s.nitro.strobeDelaySec
    let nav = ctx.signals.isNavActive ? 1.0 : 0.0
    let ready = ignition && delay <= 3.05
    if ctx.fx.didSnap {
        aliveMotion.scene = scene
        aliveMotion.previousScene = scene
        aliveMotion.sceneAge = aliveWipeDuration
        aliveMotion.paneScenes = [scene]
        aliveMotion.paneEnds = [1.0]
        aliveMotion.coastPortrait = portrait
        aliveMotion.district = district
        aliveMotion.midnight = midnight
        aliveMotion.navShift = nav
        aliveMotion.boostTime = 0.0
        aliveMotion.boostDuration = dClamp(delay, 0.0, 3.0)
        aliveMotion.boostAlpha = ready ? (delay <= 0.001 ? 1.0 : 0.47) : 0.0
        aliveMotion.boostReady = ready
        return
    }
    if scene != aliveMotion.scene {
        aliveRetainPanes()
        aliveMotion.previousScene = aliveMotion.scene
        aliveMotion.scene = scene
        aliveMotion.sceneAge = 0.0
    } else {
        aliveMotion.sceneAge = dMin(aliveWipeDuration, aliveMotion.sceneAge + dt)
    }
    aliveMotion.coastPortrait = reactiveExpEase(aliveMotion.coastPortrait, portrait, dt, 0.095)
    aliveMotion.district = reactiveExpEase(aliveMotion.district, district, dt, 0.10)
    aliveMotion.midnight = reactiveExpEase(aliveMotion.midnight, midnight, dt, 0.10)
    aliveMotion.navShift = reactiveExpEase(aliveMotion.navShift, nav, dt, 0.14)
    if ready {
        if !aliveMotion.boostReady {
            aliveMotion.boostTime = 0.0
            aliveMotion.boostDuration = dClamp(delay, 0.0, 3.0)
        } else {
            aliveMotion.boostTime = dMin(aliveMotion.boostDuration, aliveMotion.boostTime + ctx.fx.dt)
        }
        aliveMotion.boostAlpha = aliveMotion.boostDuration <= 0.001 ? 1.0 : dMin(1.0, dMax(0.47, aliveMotion.boostAlpha) + dt / 0.12)
    } else {
        aliveMotion.boostAlpha = dMax(0.0, aliveMotion.boostAlpha - dt / 0.30)
    }
    aliveMotion.boostReady = ready
}

private func aliveSceneTile(canvas: DashCanvas, tile: String, rect: DashRect, alpha: Double) {
    if alpha <= 0.003 { return }
    canvas.drawImage(name: tile, cx: rect.midX, cy: rect.midY, width: rect.width, height: rect.height,
        anchorX: 0.5, anchorY: 0.5, rotationDeg: 0.0, alpha: alpha)
}

private func aliveAmbience(canvas: DashCanvas, rect: DashRect, phase: Double, coast: Double) {
    if coast > 0.004 {
        // Hull, sail and fine glints stay on the water plane.
        let boatX = rect.x + rect.width * (0.705 + 0.025 * dSin(phase * 0.19))
        let boatY = rect.y + rect.height * (0.677 + 0.003 * dSin(phase * 1.4))
        let u = rect.height / 410.0
        let sail = DashPath()
        sail.moveTo(boatX - 7.0 * u, boatY)
        sail.lineTo(boatX, boatY - 15.0 * u)
        sail.lineTo(boatX + 1.0 * u, boatY)
        sail.close()
        canvas.fillPath(path: sail, color: rgba(255.0, 226.0, 165.0, coast * 0.85))
        canvas.drawLine(x1: boatX - 8.0 * u, y1: boatY + 1.0 * u, x2: boatX + 5.0 * u, y2: boatY + 1.0 * u,
            color: rgba(65.0, 43.0, 62.0, coast), width: 1.9, cap: DashLineCap.round)
        for i in 0..<6 {
            let n = toDouble(i)
            let x = rect.x + rect.width * (0.67 + 0.018 * n) + 5.0 * dSin(phase + n)
            let y = rect.y + rect.height * (0.69 + 0.009 * n)
            let shimmer = 0.18 + 0.10 * dSin(phase * 0.65 + n * 1.41)
            canvas.drawLine(x1: x, y1: y, x2: x + 11.0 + 1.4 * n, y2: y, color: rgba(255.0, 210.0, 139.0, coast * shimmer),
                width: 1.15, cap: DashLineCap.round)
        }
    }
    if coast > 0.004 {
        let drift = dRem(phase * 0.013, 1.0)
        let cloudOpacity = smoothstep(drift * 8.0) * smoothstep((1.0 - drift) * 8.0)
        canvas.drawRadialGlow(cx: rect.x + rect.width * (0.27 + 0.40 * drift), cy: rect.y + rect.height * 0.21,
            radius: 26.0, innerColor: rgba(251.0, 166.0, 186.0, coast * 0.14 * cloudOpacity),
            outerColor: rgba(251.0, 166.0, 186.0, 0.0))
        canvas.drawImage(name: "alive_fronds", cx: rect.maxX + 8.0, cy: rect.y - 3.0, width: rect.width * 0.265,
            height: rect.height * 0.32, anchorX: 1.0, anchorY: 0.0, rotationDeg: dSin(phase * 0.91) * 2.3, alpha: coast)
    }
}

private func aliveArtPatch(canvas: DashCanvas, name: String, rect: DashRect, x: Double, y: Double, w: Double, h: Double, alpha: Double) {
    canvas.drawImage(name: name, cx: rect.x + rect.width * x, cy: rect.y + rect.height * y,
        width: rect.width * w, height: rect.height * h, anchorX: 0.0, anchorY: 0.0, rotationDeg: 0.0, alpha: alpha)
}

private func aliveWetlands(canvas: DashCanvas, rect: DashRect, phase: Double) {
    let rippleX = 0.584 + 0.008 * dSin(phase * 1.11)
    let rippleY = 0.498 + 0.006 * dSin(phase * 1.43 + 0.8)
    aliveArtPatch(canvas: canvas, name: "alive_ripple", rect: rect, x: rippleX, y: rippleY,
        w: 0.339, h: 0.375, alpha: 0.67 + 0.21 * dSin(phase * 1.26))
    let fog = 0.5 + 0.5 * dSin(phase * 0.49)
    let mist = DashRect(x: rect.x + rect.width * 0.18, y: rect.y + rect.height * (0.329 + fog * 0.019),
        width: rect.width * 0.66, height: rect.height * 0.09)
    canvas.fillLinearGradient(rect: mist, x1: mist.midX, y1: mist.minY, x2: mist.midX, y2: mist.maxY,
        colors: [rgba(195.0, 225.0, 225.0, 0.0), rgba(195.0, 225.0, 225.0, 0.15 + fog * 0.08),
                 rgba(195.0, 225.0, 225.0, 0.0)], locations: [0.0, 0.48, 1.0])
    for i in 0..<3 {
        let n = toDouble(i)
        let x = i == 0 ? 0.053 : (i == 1 ? 0.94 : 1.018)
        let y = i == 0 ? 0.86 : (i == 1 ? 0.92 : 1.01)
        let w = i == 0 ? 0.28 : (i == 1 ? 0.22 : 0.32)
        let sway = 7.2 * dSin(phase * (0.83 + n * 0.07) + n * 1.51) + 2.1 * dSin(phase * 2.0 + n)
        canvas.drawImage(name: "alive_reeds", cx: rect.x + rect.width * x, cy: rect.y + rect.height * y,
            width: rect.width * w, height: rect.height * (i == 0 ? 0.39 : 0.34),
            anchorX: 0.5, anchorY: 1.0, rotationDeg: sway, scaleX: i == 1 ? -1.0 : 1.0, scaleY: 1.0, alpha: 1.0)
    }
}

private func aliveDistrictLeaves(canvas: DashCanvas, rect: DashRect, phase: Double) {
    // This feathered patch is sampled from the approved district image itself.
    // Keep the palm attached at the original top-right trunk.
    let sway = 2.7 * dSin(phase * 1.23) + 0.9 * dSin(phase * 2.48 + 0.6)
    canvas.drawImage(name: "alive_canopy", cx: rect.maxX, cy: rect.minY, width: rect.width * 0.149, height: rect.height * 0.315,
        anchorX: 1.0, anchorY: 0.0, rotationDeg: sway, alpha: 1.0)
    let veil = DashRect(x: rect.x + rect.width * 0.74, y: rect.y + rect.height * 0.25, width: rect.width * 0.24, height: rect.height * 0.32)
    canvas.fillLinearGradient(rect: veil, x1: veil.midX, y1: veil.minY, x2: veil.midX, y2: veil.maxY,
        colors: [rgba(228.0, 205.0, 255.0, 0.0), rgba(228.0, 205.0, 255.0, 0.09 + 0.05 * dSin(phase * 0.7)),
                 rgba(228.0, 205.0, 255.0, 0.0)], locations: [0.0, 0.54, 1.0])
}

private func aliveNightWindows(canvas: DashCanvas, rect: DashRect, phase: Double) {
    let west = 0.40 + 0.34 * dSin(phase * 1.27)
    let east = 0.44 + 0.33 * dSin(phase * 2.1 + 1.5)
    aliveArtPatch(canvas: canvas, name: "alive_facade_west", rect: rect, x: 0.049, y: 0.234, w: 0.428, h: 0.361, alpha: west)
    aliveArtPatch(canvas: canvas, name: "alive_facade_east", rect: rect, x: 0.636, y: 0.090, w: 0.340, h: 0.569, alpha: east)
    aliveArtPatch(canvas: canvas, name: "alive_facade_reflect", rect: rect, x: 0.658, y: 0.698, w: 0.342, h: 0.216,
        alpha: 0.11 + 0.58 * east)
}

private func aliveBlink(canvas: DashCanvas, left: Double, top: Double, width: Double, height: Double, alpha: Double) {
    if alpha <= 0.01 { return }
    canvas.save()
    canvas.translate(dx: left, dy: top)
    canvas.scale(sx: width / 594.0, sy: height / 680.0)
    let skin = rgba(205.0, 111.0, 55.0, alpha)
    let lash = rgba(56.0, 24.0, 16.0, alpha)
    let near = DashPath()
    near.moveTo(253.0, 99.0)
    near.quadTo(280.0, 91.0, 298.0, 105.0)
    near.quadTo(275.0, 111.0, 253.0, 99.0)
    near.close()
    canvas.fillPath(path: near, color: skin)
    let curve = DashPath()
    curve.moveTo(254.0, 99.0)
    curve.quadTo(275.0, 108.0, 297.0, 105.0)
    curve.moveTo(327.0, 109.5)
    curve.quadTo(342.0, 113.0, 348.0, 119.0)
    canvas.strokePath(path: curve, color: lash, lineWidth: 2.1, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}

private func alivePortrait(canvas: DashCanvas, name: String, center: Double, baseY: Double, width: Double, aspect: Double,
    phase: Double, opacity: Double) {
    if opacity <= 0.003 { return }
    let w = dMin(width, (baseY - 70.0) / (aspect * 1.013))
    let h = w * aspect * (1.0 + 0.012 * dSin(phase * 1.2))
    let centerX = center + 0.8 * dSin(phase * 0.8)
    let rotation = name == "alive_woman" ? 0.0 : 0.24 * dSin(phase * 0.7)
    canvas.drawImage(name: name, cx: centerX, cy: baseY, width: w, height: h,
        anchorX: 0.5, anchorY: 1.0, rotationDeg: rotation, alpha: opacity)
    if name == "alive_woman" {
        let blink = 1.0 - dClamp(dAbs(dRem(phase + 0.8, 5.7) - 2.8) / 0.085, 0.0, 1.0)
        aliveBlink(canvas: canvas, left: centerX - w * 0.5, top: baseY - h, width: w, height: h,
            alpha: opacity * smoothstep(blink))
    }
}

private func aliveScene(canvas: DashCanvas, visible: DashRect, art: DashRect, iconAspect: Double, navDockedLeft: Bool,
    phase: Double, scene: Int, portraits: Double, drift: Double) {
    let tile = scene == 5 ? "alive_midnight" : (scene == 3 ? "alive_district" : (scene == 1 ? "alive_wetlands" : "alive_coast"))
    let moved = DashRect(x: visible.x + drift - dAbs(drift), y: visible.y,
        width: visible.width + dAbs(drift) * 2.0, height: visible.height)
    aliveSceneTile(canvas: canvas, tile: tile, rect: moved, alpha: 1.0)
    if scene == 1 {
        aliveWetlands(canvas: canvas, rect: moved, phase: phase)
    } else if scene == 3 {
        aliveDistrictLeaves(canvas: canvas, rect: moved, phase: phase)
    } else if scene == 5 {
        aliveNightWindows(canvas: canvas, rect: moved, phase: phase)
    } else {
        aliveAmbience(canvas: canvas, rect: visible, phase: phase, coast: 1.0)
    }
    if portraits <= 0.003 || scene == 1 { return }
    let move = aliveMotion.navShift
    let fit = dClamp(art.width / 744.0, 0.75, 1.0)
    let origin = art.minX + dLerp(143.0 * fit, navDockedLeft ? art.width * 0.51 : 143.0 * fit, move) + 1.6 * drift
    canvas.save()
    canvas.clipRect(rect: DashRect(x: art.minX, y: art.y, width: art.width, height: 290.0))
    if scene == 0 {
        alivePortrait(canvas: canvas, name: "alive_man", center: origin, baseY: 350.0, width: 282.0 * fit,
            aspect: (680.0 / 699.0) * iconAspect, phase: phase, opacity: aliveMotion.coastPortrait * portraits)
    } else if scene == 3 {
        alivePortrait(canvas: canvas, name: "alive_woman", center: origin + 9.0 * move, baseY: 350.0, width: 245.0 * fit,
            aspect: (680.0 / 594.0) * iconAspect, phase: phase + 1.5, opacity: portraits)
    } else {
        alivePortrait(canvas: canvas, name: "alive_duo", center: origin + 26.0 * fit, baseY: 350.0, width: 320.0 * fit,
            aspect: (609.0 / 700.0) * iconAspect, phase: phase + 3.0, opacity: portraits)
    }
    canvas.restore()
}

private func alivePane(canvas: DashCanvas, visible: DashRect, art: DashRect, iconAspect: Double, navDockedLeft: Bool,
    phase: Double, scene: Int, portraits: Double, left: Double, right: Double, drift: Double) {
    if right - left < 0.0001 { return }
    let slant = visible.height * 0.46
    let span = visible.width + slant
    let start = visible.x + left * span - slant
    let end = visible.x + right * span - slant
    let pane = DashPath()
    pane.moveTo(start + slant - 1.0, visible.minY)
    pane.lineTo(end + slant + 1.0, visible.minY)
    pane.lineTo(end + 1.0, visible.maxY)
    pane.lineTo(start - 1.0, visible.maxY)
    pane.close()
    canvas.save()
    canvas.clipPath(path: pane, evenOdd: false)
    aliveScene(canvas: canvas, visible: visible, art: art, iconAspect: iconAspect, navDockedLeft: navDockedLeft,
        phase: phase, scene: scene, portraits: portraits, drift: drift)
    canvas.restore()
}

private func aliveWipeEdge(canvas: DashCanvas, visible: DashRect, t: Double, strength: Double) {
    if strength <= 0.005 || t <= 0.0 || t >= 1.0 { return }
    let slant = visible.height * 0.46
    let edge = visible.x + t * (visible.width + slant) - slant
    let bloom = DashPath()
    bloom.moveTo(edge + slant - 32.0, visible.minY)
    bloom.lineTo(edge + slant + 8.0, visible.minY)
    bloom.lineTo(edge + 8.0, visible.maxY)
    bloom.lineTo(edge - 32.0, visible.maxY)
    bloom.close()
    canvas.fillPath(path: bloom, color: rgba(240.0, 39.0, 118.0, 0.18 * strength))
    canvas.drawLine(x1: edge + slant, y1: visible.minY, x2: edge, y2: visible.maxY,
        color: rgba(255.0, 38.0, 126.0, 0.50 * strength), width: 9.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: edge + slant - 4.0, y1: visible.minY, x2: edge - 4.0, y2: visible.maxY,
        color: rgba(255.0, 203.0, 230.0, 0.92 * strength), width: 2.2, cap: DashLineCap.butt)
    canvas.drawLine(x1: edge + slant + 8.0, y1: visible.minY, x2: edge + 8.0, y2: visible.maxY,
        color: rgba(64.0, 221.0, 255.0, 0.88 * strength), width: 2.6, cap: DashLineCap.butt)
    for i in 0..<6 {
        let n = toDouble(i)
        let f = dRem(0.12 + n * 0.139 + t * 0.18, 1.0)
        let y = visible.minY + f * visible.height
        let x = edge + (1.0 - f) * slant - 14.0 - dRem(n * 32.0, 65.0)
        canvas.drawLine(x1: x - 15.0 - n * 3.0, y1: y + 4.0, x2: x, y2: y,
            color: rgba(255.0, 115.0, 173.0, 0.64 * strength), width: 1.6, cap: DashLineCap.round)
    }
}

private func aliveTunnelGlow(canvas: DashCanvas, rect: DashRect, phase: Double, alpha: Double) {
    let vx = rect.x + rect.width * 0.655
    let vy = rect.y + rect.height * 0.661
    for i in 0..<10 {
        let index = toDouble(i)
        let travel = dRem(phase * 0.81 + index * 0.191, 1.0)
        let depth = travel * travel
        let left = i < 5
        let dx = rect.width * (left ? -0.73 : 0.41)
        let dy = rect.height * (left ? -0.51 : -0.63)
        let lightX = vx + dx * depth
        let lightY = vy + dy * depth
        let w = rect.width * (0.018 + 0.24 * depth)
        let h = rect.height * (0.006 + 0.050 * depth)
        let vis = smoothstep(travel * 6.0) * smoothstep((1.0 - travel) * 6.0) * alpha
        let angle = left ? 17.3 : -34.2
        canvas.drawImage(name: "alive_tunnel_glint", cx: lightX, cy: lightY, width: w, height: h,
            anchorX: 0.5, anchorY: 0.5, rotationDeg: angle, alpha: vis * 0.84)
        let reflectionX = vx + dx * depth * 0.62
        let reflectionY = vy + rect.height * (0.09 + 0.27 * depth)
        canvas.drawImage(name: "alive_tunnel_glint", cx: reflectionX, cy: reflectionY, width: w * 0.74, height: h * 0.78,
            anchorX: 0.5, anchorY: 0.5, rotationDeg: left ? -30.0 : 40.0, alpha: vis * 0.28)
    }
}

private func aliveArt(canvas: DashCanvas, visible: DashRect, art: DashRect, iconAspect: Double, navDockedLeft: Bool, navActive: Bool, phase: Double) {
    let boost = smoothstep(aliveMotion.boostAlpha)
    let edge = aliveWipeProgress(aliveMotion.sceneAge)
    let portraits = navActive ? 0.0 : (1.0 - smoothstep(dClamp(aliveMotion.boostAlpha * 1.24, 0.0, 1.0)))
    canvas.save()
    canvas.clipRect(rect: visible)
    if boost < 0.997 {
        if edge < 0.9999 {
            let scenes = aliveMotion.paneScenes
            let ends = aliveMotion.paneEnds
            var left = edge
            for i in 0..<scenes.count {
                if ends[i] > left {
                    alivePane(canvas: canvas, visible: visible, art: art, iconAspect: iconAspect, navDockedLeft: navDockedLeft,
                        phase: phase, scene: scenes[i], portraits: portraits, left: left, right: ends[i], drift: -4.0 * dSin(DASH_PI * edge))
                    left = ends[i]
                }
            }
            alivePane(canvas: canvas, visible: visible, art: art, iconAspect: iconAspect, navDockedLeft: navDockedLeft,
                phase: phase, scene: aliveMotion.scene, portraits: portraits, left: 0.0, right: edge, drift: 8.0 * dSin(DASH_PI * edge))
            aliveWipeEdge(canvas: canvas, visible: visible, t: edge, strength: dSin(DASH_PI * edge) * (1.0 - boost))
        } else {
            aliveScene(canvas: canvas, visible: visible, art: art, iconAspect: iconAspect, navDockedLeft: navDockedLeft,
                phase: phase, scene: aliveMotion.scene, portraits: portraits, drift: 0.0)
        }
    }
    if boost > 0.003 {
        aliveSceneTile(canvas: canvas, tile: "alive_tunnel", rect: visible, alpha: boost)
        canvas.fillRect(rect: visible, color: rgba(13.0, 7.0, 25.0, 0.17 * boost))
        aliveTunnelGlow(canvas: canvas, rect: visible, phase: phase, alpha: boost)
    }
    canvas.restore()
}

private func aliveBoostProgress() -> Double {
    if aliveMotion.boostDuration <= 0.001 { return 1.0 }
    return dClamp(aliveMotion.boostTime / aliveMotion.boostDuration, 0.0, 1.0)
}

private func aliveAlarmEdges(canvas: DashCanvas, width: Double, height: Double) {
    let fade = smoothstep(aliveMotion.boostAlpha)
    if fade <= 0.004 { return }
    let progress = aliveBoostProgress()
    let cycle = dSin(DASH_PI * 3.0 * progress)
    let pulse = cycle * cycle * (1.0 - progress) * 0.40
    let intensity = fade * (0.60 + pulse)
    let red = rgba(253.0, 17.0, 48.0, intensity)
    let pink = rgba(225.0, 10.0, 42.0, intensity * 0.42)
    let clear = rgba(225.0, 10.0, 42.0, 0.0)
    let bandX = dMin(width * 0.20, height * 0.26)
    let bandY = height * 0.16
    canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: 0.0, width: bandX, height: height),
        x1: 0.0, y1: 0.0, x2: bandX, y2: 0.0, colors: [red, pink, clear], locations: [0.0, 0.25, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: width - bandX, y: 0.0, width: bandX, height: height),
        x1: width, y1: 0.0, x2: width - bandX, y2: 0.0, colors: [red, pink, clear], locations: [0.0, 0.25, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: 0.0, width: width, height: bandY),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: bandY, colors: [red, pink, clear], locations: [0.0, 0.23, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: height - bandY, width: width, height: bandY),
        x1: 0.0, y1: height, x2: 0.0, y2: height - bandY, colors: [red, pink, clear], locations: [0.0, 0.23, 1.0])
}

// FluxVM does not expose a dedicated vehicle model field. Track whether this
// live Ninebot BLE connection has reported real C/F gears (Dz110P Mk2) so only
// that model maps raw=4 ("4") to X1, leaving demo and other models untouched.
private func aliveUpdateMk2Session(s: TelemetrySnapshot, gear: VehicleGearReading) {
    if !s.bleConnected || s.isSimulated {
        aliveMotion.mk2GearSession = false
        return
    }
    if !gear.hasData { return }
    if gear.isSamplePreview || gear.source != VehicleGearSource.ninebotBLE {
        aliveMotion.mk2GearSession = false
        return
    }
    if gear.label == "C" || gear.label == "F" {
        aliveMotion.mk2GearSession = true
    } else if gear.label == "D" || gear.label == "S" {
        aliveMotion.mk2GearSession = false
    }
}

// Only the demo selector translates the stock D/S buttons to this theme's C/F labels.
private func aliveResolvedGearLabel(_ gear: VehicleGearReading, s: TelemetrySnapshot) -> String {
    if s.isSimulated {
        if gear.label == "D" { return "C" }
        if gear.label == "S" { return "F" }
        return gear.label
    }
    if aliveMotion.mk2GearSession && s.bleConnected && !gear.isSamplePreview && gear.source == VehicleGearSource.ninebotBLE {
        if let raw = gear.rawValue {
            if raw == 4 && gear.label == "4" { return "X1" }
        }
    }
    return gear.label
}

private func aliveIsCoastalGear(_ label: String) -> Bool {
    return label == "E" || label == "x1" || label == "X1"
}

private func aliveSceneID(_ label: String) -> Int {
    if label == "A" { return 1 }
    if label == "C" { return 3 }
    if label == "F" || label == "x2" || label == "X2" { return 5 }
    return 0
}

private func aliveStarLevel(_ scene: Int) -> Int {
    return scene == 1 ? 0 : scene
}

private func aliveWantedIcons(canvas: DashCanvas, level: Int, coastalGear: Bool, right: Double, y: Double,
    size: Double, gap: Double, iconAspect: Double, opacity: Double) {
    if opacity <= 0.004 || (level == 0 && !coastalGear) { return }
    let stride = size + gap
    let x = right - size
    if level == 5 {
        aliveSmallIcon(canvas: canvas, x: x - stride * 3.0, y: y, size: size, iconAspect: iconAspect, kind: 0, opacity: opacity)
        aliveSmallIcon(canvas: canvas, x: x - stride * 2.0, y: y, size: size, iconAspect: iconAspect, kind: 1, opacity: opacity)
        sixIconNitroHanger(canvas: canvas, x: x - stride, y: y, size: size, iconAspect: iconAspect, mix: opacity)
    } else {
        if level == 3 {
            sixIconNitroHanger(canvas: canvas, x: x - stride * 2.0, y: y, size: size, iconAspect: iconAspect, mix: opacity)
        }
        sixIconNitroPerson(canvas: canvas, x: x - stride, y: y, size: size, iconAspect: iconAspect, mix: opacity)
    }
    sixIconNitroCar(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect, mix: opacity)
}

private func aliveAlarmIcon(canvas: DashCanvas, index: Int, size: Double, gap: Double, iconAspect: Double, t: Double, alpha: Double) {
    let age = (t - 0.25 - toDouble(4 - index) * 0.13) / 0.16
    let p = dClamp(age, 0.0, 1.0)
    if p <= 0.001 { return }
    let lift = 5.0 * (1.0 - smoothstep(p))
    let bounce = 1.0 - 0.24 * (1.0 - p) + 0.13 * dSin(DASH_PI * p)
    let scaled = size * bounce
    let x = toDouble(index - 2) * (size + gap) - scaled * 0.5
    let y = 40.0 + (size - scaled) * 0.5 - lift
    let a = alpha * smoothstep(p * 1.4)
    if index == 0 {
        aliveSmallIcon(canvas: canvas, x: x, y: y, size: scaled, iconAspect: iconAspect, kind: 0, opacity: a)
    } else if index == 1 {
        aliveSmallIcon(canvas: canvas, x: x, y: y, size: scaled, iconAspect: iconAspect, kind: 1, opacity: a)
    } else if index == 2 {
        sixIconNitroHanger(canvas: canvas, x: x, y: y, size: scaled, iconAspect: iconAspect, mix: a)
    } else if index == 3 {
        sixIconNitroCar(canvas: canvas, x: x, y: y, size: scaled, iconAspect: iconAspect, mix: a)
    } else {
        aliveSmallIcon(canvas: canvas, x: x, y: y, size: scaled, iconAspect: iconAspect, kind: 2, opacity: a)
    }
}

private func aliveWantedRow(canvas: DashCanvas, top: DashRect, iconAspect: Double, isCompact: Bool, level: Int, coastalGear: Bool,
    screenCenter: Double, navActive: Bool, navDockedLeft: Bool, navClearLeft: Double, navClearRight: Double) {
    let t = aliveBoostProgress()
    let alpha = smoothstep(aliveMotion.boostAlpha)
    let slot = 36.0
    let step = 37.0
    let iconSize = isCompact ? 28.5 : 30.0
    let gap = isCompact ? 5.0 : 6.0
    let right = (navActive && !navDockedLeft) ? dMin(navClearRight - 10.0, top.maxX - 27.0) : (top.maxX - 27.0)
    let regularAlpha = 1.0 - smoothstep(dClamp(aliveMotion.boostAlpha * 1.75, 0.0, 1.0))
    if regularAlpha > 0.004 {
        let left = right - 221.0
        for i in 0..<6 {
            let x = left + toDouble(i) * step
            let previousLevel = aliveStarLevel(aliveMotion.previousScene)
            let previous = i >= 6 - previousLevel
            let active = i >= 6 - level
            let elapsed = aliveMotion.sceneAge
            let gainTime = elapsed - 0.045 - toDouble(iMax(0, 5 - i - previousLevel)) * 0.0285
            let addedLight = smoothstep(dClamp(gainTime / 0.075, 0.0, 1.0))
            let removedLight = dClamp((i >= 3 ? aliveMotion.district : 0.0) + (i >= 1 ? aliveMotion.midnight : 0.0), 0.0, 1.0)
            let light = active ? (previous ? 1.0 : addedLight) : removedLight
            let pop = active && !previous ? 0.12 * dSin(DASH_PI * dClamp(gainTime / 0.115, 0.0, 1.0)) : 0.0
            sixIconStar(canvas: canvas, x: x, y: top.y + 12.0, size: slot, iconAspect: iconAspect,
                light: light, pop: pop, opacity: regularAlpha)
        }
        aliveWantedIcons(canvas: canvas, level: level, coastalGear: coastalGear, right: right,
            y: top.y + 52.0, size: iconSize, gap: gap, iconAspect: iconAspect, opacity: regularAlpha)
    }
    if alpha <= 0.004 { return }
    let center: Double
    var scale: Double
    if navActive {
        let openL = dMax(top.minX + 10.0, navClearLeft)
        let openR = dMin(top.maxX - 10.0, navClearRight)
        center = (openL + openR) * 0.5
        let halfW = dMax(24.0, (openR - openL) * 0.5)
        let maxHScale = (242.0 - (top.y + 12.0) - 8.0) / (40.0 + iconSize)
        scale = dMin(dClamp(halfW / 110.5, 0.24, 1.25), dClamp(maxHScale, 0.24, 1.25))
    } else {
        center = dClamp(screenCenter, top.minX + 35.0, top.maxX - 35.0)
        let halfWidth = dMin(center - top.minX, top.maxX - center) - 10.0
        scale = dClamp(halfWidth / 110.5, 0.24, 2.0)
    }
    canvas.save()
    canvas.translate(dx: center, dy: top.y + 12.0)
    canvas.scale(sx: scale, sy: scale)
    for i in 0..<6 {
        let x = -110.5 + toDouble(i) * step
        let age = t - (0.035 + toDouble(5 - i) * 0.143)
        let light = smoothstep(dClamp(age / 0.105, 0.0, 1.0))
        let impact = dSin(DASH_PI * dClamp(age / 0.19, 0.0, 1.0))
        let glow = (0.21 * light + impact * 0.29) * alpha
        canvas.drawRadialGlow(cx: x + 18.0, cy: 18.0, radius: 21.0,
            innerColor: rgba(255.0, 20.0, 62.0, glow), outerColor: rgba(255.0, 20.0, 62.0, 0.0))
        if i == 0 && age > 0.0 && age < 0.22 {
            let ring = age / 0.22
            canvas.drawArc(cx: x + 18.0, cy: 18.0, radius: 15.0 + 15.0 * ring, startDeg: 0.0, endDeg: 360.0,
                color: rgba(255.0, 76.0, 101.0, 0.66 * (1.0 - ring) * alpha),
                lineWidth: 1.7 * (1.0 - ring) + 0.4, cap: DashLineCap.round)
            canvas.drawLine(x1: x - 7.0 - 24.0 * ring, y1: 26.0, x2: x + 12.0, y2: 21.0,
                color: rgba(255.0, 89.0, 124.0, 0.82 * (1.0 - ring) * alpha), width: 1.35, cap: DashLineCap.round)
        }
        sixIconStar(canvas: canvas, x: x, y: 0.0, size: slot, iconAspect: iconAspect,
            light: light, pop: impact * (i == 0 ? 0.20 : 0.13), opacity: alpha)
    }
    for i in 0..<5 {
        aliveAlarmIcon(canvas: canvas, index: i, size: iconSize, gap: gap, iconAspect: iconAspect, t: t, alpha: alpha)
    }
    canvas.restore()
}

private func aliveSmallIcon(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double, kind: Int, opacity: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    sixIconNitroCircle(canvas: canvas, mix: opacity)
    let ink = withAlpha(sixCream(), opacity)
    let shape = DashPath()
    if kind == 0 {
        // Security-camera silhouette.
        shape.moveTo(14.0, 19.0)
        shape.lineTo(42.0, 24.0)
        shape.lineTo(42.0, 28.0)
        shape.lineTo(51.0, 25.0)
        shape.lineTo(49.0, 43.0)
        shape.lineTo(41.0, 38.0)
        shape.lineTo(39.0, 40.0)
        shape.lineTo(12.0, 34.0)
        shape.close()
        canvas.fillPath(path: shape, color: ink)
        canvas.drawLine(x1: 25.0, y1: 38.0, x2: 25.0, y2: 48.0, color: ink, width: 4.0, cap: DashLineCap.round)
        canvas.drawLine(x1: 25.0, y1: 48.0, x2: 16.0, y2: 48.0, color: ink, width: 4.0, cap: DashLineCap.round)
    } else if kind == 1 {
        // Two heads and two shoulders, with a visible separation at small sizes.
        for i in 0..<2 {
            let headX = 22.0 + toDouble(i) * 20.0
            canvas.fillCircle(cx: headX, cy: 25.0, radius: 7.5, color: ink)
            canvas.drawLine(x1: headX - 6.0, y1: 43.0, x2: headX + 6.0, y2: 43.0, color: ink, width: 7.0, cap: DashLineCap.round)
        }
    } else {
        // Abstract arcade silhouette, decorative only.
        shape.moveTo(15.0, 23.0)
        shape.lineTo(49.0, 23.0)
        shape.lineTo(47.0, 32.0)
        shape.lineTo(35.0, 32.0)
        shape.lineTo(28.0, 45.0)
        shape.lineTo(17.0, 45.0)
        shape.lineTo(21.0, 32.0)
        shape.lineTo(15.0, 32.0)
        shape.close()
        canvas.fillPath(path: shape, color: ink)
    }
    canvas.restore()
}

private func sixNavRoute(canvas: DashCanvas, nav: NavigationHUDState, riderX: Double, riderY: Double, scale: Double) {
    if nav.passedPoints.count >= 2 {
        let passed = DashPath()
        var started = false
        for point in nav.passedPoints {
            let x = riderX + point.x * scale
            let y = riderY + point.y * scale
            if !started {
                passed.moveTo(x, y)
                started = true
            } else {
                passed.lineTo(x, y)
            }
        }
        if started {
            let dash = dMax(4.0, 6.0 * scale)
            canvas.strokePath(path: passed, color: rgba(249.0, 237.0, 212.0, 0.34), lineWidth: dMax(2.2, 3.6 * scale),
                cap: DashLineCap.round, join: DashLineJoin.round, dash: [dash, dash])
        }
    }
    let route = DashPath()
    var first = true
    for point in nav.upcomingPoints {
        let x = riderX + point.x * scale
        let y = riderY + point.y * scale
        if first {
            route.moveTo(x, y)
            first = false
        } else {
            route.lineTo(x, y)
        }
    }
    if nav.upcomingPoints.count >= 2 {
        canvas.strokePath(path: route, color: rgba(4.0, 2.0, 7.0, 0.94), lineWidth: dMax(6.5, 11.5 * scale),
            cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
        canvas.strokePath(path: route, color: rgba(255.0, 216.0, 49.0), lineWidth: dMax(4.0, 7.0 * scale),
            cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    }
    if nav.hasNextTurnPoint {
        let tx = riderX + nav.nextTurnX * scale
        let ty = riderY + nav.nextTurnY * scale
        canvas.fillCircle(cx: tx, cy: ty, radius: dMax(4.0, 6.4 * scale), color: rgba(255.0, 176.0, 56.0, 0.42))
        canvas.fillCircle(cx: tx, cy: ty, radius: dMax(2.2, 3.3 * scale), color: rgba(255.0, 255.0, 255.0, 0.96))
    }
    if nav.hasDestPoint {
        let size = dMax(16.0, 28.0 * scale)
        sixIconDestination(canvas: canvas, x: riderX + nav.destX * scale - size * 0.5,
            y: riderY + nav.destY * scale - size * 0.5, size: size, iconAspect: 1.0)
    }
}

private func sixNavRemainingText(_ nav: NavigationHUDState) -> String {
    if nav.status == NavigationStatus.planning { return "路线规划中" }
    if nav.status == NavigationStatus.rerouting { return "偏航重算中" }
    if nav.status == NavigationStatus.arrived { return "已到达目的地" }
    let hasDist = nav.remainingDistanceMeters > 0.0
    let hasTime = nav.remainingDurationSeconds > 0.0
    if hasDist && hasTime {
        return "\(navFormatRemainingDist(nav.remainingDistanceMeters)) / \(navFormatRemainingTime(nav.remainingDurationSeconds))"
    }
    if hasDist { return navFormatRemainingDist(nav.remainingDistanceMeters) }
    if hasTime { return navFormatRemainingTime(nav.remainingDurationSeconds) }
    return ""
}

private func sixNavDeck(canvas: DashCanvas, mirrored: Bool) {
    let deck = DashPath()
    if mirrored {
        deck.moveTo(0.0, 388.0)
        deck.lineTo(185.0, 326.0)
        deck.lineTo(268.0, 248.0)
        deck.lineTo(558.0, 248.0)
        deck.lineTo(594.0, 415.0)
        deck.lineTo(1024.0, 415.0)
        deck.lineTo(1024.0, 600.0)
        deck.lineTo(0.0, 600.0)
        deck.close()
    } else {
        deck.moveTo(0.0, 415.0)
        deck.lineTo(410.0, 415.0)
        deck.lineTo(432.0, 248.0)
        deck.lineTo(706.0, 248.0)
        deck.lineTo(748.0, 326.0)
        deck.lineTo(1024.0, 388.0)
        deck.lineTo(1024.0, 600.0)
        deck.lineTo(0.0, 600.0)
        deck.close()
    }
    canvas.fillPath(path: deck, color: rgba(27.0, 13.0, 32.0))
}

private func sixNavPeakSpeed(canvas: DashCanvas, maxSpeedKmh: Double, x: Double) {
    guard maxSpeedKmh > 0.0 else { return }
    let ink = sixCream()
    sixText(canvas: canvas, text: "本次最高车速", x: x, y: 268.0, size: 19.0, span: 155.0, color: withAlpha(ink, 0.80))
    sixText(canvas: canvas, text: "\(fmt0(maxSpeedKmh)) km/h", x: x, y: 294.0, size: 26.0, span: 175.0, color: ink)
}

private func sixNavHeader(canvas: DashCanvas, nav: NavigationHUDState, cardX: Double, cardY: Double, cardW: Double, iconAspect: Double) {
    let iconSize = 54.0
    let iconX = cardX + 36.0
    let iconY = cardY + 19.0
    let maneuver = nav.maneuver
    if maneuver == NavigationManeuver.left {
        sixIconLeft(canvas: canvas, x: iconX, y: iconY, size: iconSize, iconAspect: iconAspect)
    } else if maneuver == NavigationManeuver.right {
        sixIconRight(canvas: canvas, x: iconX, y: iconY, size: iconSize, iconAspect: iconAspect)
    } else {
        canvas.save()
        sixIconTransform(canvas: canvas, x: iconX, y: iconY, size: iconSize, iconAspect: iconAspect)
        sixIconBadge(canvas: canvas)
        drawNavTurnGlyph(canvas: canvas, cx: 32.0, cy: 32.0, scale: 1.25, maneuver: maneuver, color: rgba(119.0, 242.0, 217.0))
        canvas.restore()
    }
    let primary: String
    let secondary: String
    if nav.status == NavigationStatus.planning {
        primary = "规划中"
        secondary = truncateLabel(strLen(nav.destinationName) > 0 ? nav.destinationName : "计算导航路线", 10)
    } else if nav.status == NavigationStatus.rerouting {
        primary = "偏航重算"
        secondary = truncateLabel(strLen(nav.destinationName) > 0 ? nav.destinationName : "重新规划中", 10)
    } else if nav.status == NavigationStatus.arrived {
        primary = "已到达"
        secondary = truncateLabel(strLen(nav.destinationName) > 0 ? nav.destinationName : "目的地附近", 10)
    } else {
        primary = navFormatLargeTurnDist(dClamp(nav.nextTurnDistanceMeters, 0.0, 100000000.0))
        let road = nav.nextRoadName
        secondary = truncateLabel(strLen(road) > 0 ? road : navManeuverActionLabel(maneuver), 10)
    }
    let textX = cardX + 106.0
    let textSpan = cardW - 134.0
    sixText(canvas: canvas, text: primary, x: textX, y: cardY + 36.0, size: 44.0, span: textSpan, color: sixCream())
    canvas.drawText(text: secondary, x: textX, y: cardY + 71.0, size: 21.0, weight: DashFontWeight.bold,
        color: rgba(249.0, 237.0, 212.0, 0.88), align: DashTextAlign.left, monoDigits: false, skew: 0.08)
}

private func sixNavBigCard(canvas: DashCanvas, ctx: DashThemeContext, nav: NavigationHUDState,
    cardX: Double, cardY: Double, cardW: Double, cardH: Double, work: DashRect, sx: Double, sy: Double, iconAspect: Double) {
    let slant = 24.0
    let headerH = 92.0
    let window = DashPath()
    window.moveTo(cardX + slant + 18.0, cardY)
    window.lineTo(cardX + cardW - 18.0, cardY)
    window.quadTo(cardX + cardW + 4.0, cardY, cardX + cardW, cardY + 22.0)
    window.lineTo(cardX + cardW - slant, cardY + cardH - 22.0)
    window.quadTo(cardX + cardW - slant - 4.0, cardY + cardH, cardX + cardW - slant - 24.0, cardY + cardH)
    window.lineTo(cardX + 18.0, cardY + cardH)
    window.quadTo(cardX - 4.0, cardY + cardH, cardX, cardY + cardH - 22.0)
    window.lineTo(cardX + slant, cardY + 22.0)
    window.quadTo(cardX + slant + 4.0, cardY, cardX + slant + 18.0, cardY)
    window.close()

    canvas.save()
    canvas.clipPath(path: window, evenOdd: false)
    canvas.fillRect(rect: DashRect(x: cardX - 6.0, y: cardY, width: cardW + 12.0, height: cardH), color: rgba(38.0, 19.0, 44.0, 0.96))

    let mapPxH = (cardH - headerH) * sy
    let useSimple = nav.simpleMode || mapPxH < 88.0
    if useSimple {
        // High-contrast Simple Navigation layout inside the A-card.
        let maneuver = nav.maneuver
        let bigSize = 84.0
        let cx = cardX + cardW * 0.5
        if maneuver == NavigationManeuver.left {
            sixIconLeft(canvas: canvas, x: cx - bigSize * 0.5, y: cardY + 52.0, size: bigSize, iconAspect: iconAspect)
        } else if maneuver == NavigationManeuver.right {
            sixIconRight(canvas: canvas, x: cx - bigSize * 0.5, y: cardY + 52.0, size: bigSize, iconAspect: iconAspect)
        } else {
            canvas.save()
            sixIconTransform(canvas: canvas, x: cx - bigSize * 0.5, y: cardY + 52.0, size: bigSize, iconAspect: iconAspect)
            sixIconBadge(canvas: canvas)
            drawNavTurnGlyph(canvas: canvas, cx: 32.0, cy: 32.0, scale: 1.45, maneuver: maneuver, color: rgba(119.0, 242.0, 217.0))
            canvas.restore()
        }
        let primary: String
        let secondary: String
        if nav.status == NavigationStatus.planning {
            primary = "规划中"
            secondary = truncateLabel(strLen(nav.destinationName) > 0 ? nav.destinationName : "计算导航路线", 12)
        } else if nav.status == NavigationStatus.rerouting {
            primary = "偏航重算"
            secondary = truncateLabel(strLen(nav.destinationName) > 0 ? nav.destinationName : "重新规划中", 12)
        } else if nav.status == NavigationStatus.arrived {
            primary = "已到达"
            secondary = truncateLabel(strLen(nav.destinationName) > 0 ? nav.destinationName : "目的地附近", 12)
        } else {
            primary = navFormatLargeTurnDist(dClamp(nav.nextTurnDistanceMeters, 0.0, 100000000.0))
            secondary = truncateLabel(strLen(nav.nextRoadName) > 0 ? nav.nextRoadName : navManeuverActionLabel(maneuver), 12)
        }
        canvas.drawText(text: primary, x: cx, y: cardY + 184.0, size: 52.0, weight: DashFontWeight.heavy,
            color: sixCream(), align: DashTextAlign.center, monoDigits: true, skew: 0.14)
        canvas.drawText(text: secondary, x: cx, y: cardY + 240.0, size: 24.0, weight: DashFontWeight.bold,
            color: rgba(249.0, 237.0, 212.0, 0.88), align: DashTextAlign.center, monoDigits: false, skew: 0.06)
    } else {
        // Clip map body below the header, then switch to 1:1 isotropic screen pixels so
        // __nav_map_backdrop tiles and Mercator route polylines stay pixel-locked on all 9 screens.
        canvas.save()
        canvas.clipRect(rect: DashRect(x: cardX - 6.0, y: cardY + headerH, width: cardW + 12.0, height: cardH - headerH))
        canvas.scale(sx: 1.0 / sx, sy: 1.0 / sy)
        canvas.translate(dx: -work.minX, dy: 58.0 * sy - work.minY)

        let mapPxLeft = work.minX + (cardX + slant * 0.28) * sx
        let mapPxRight = work.minX + (cardX + cardW - slant * 0.72) * sx
        let mapPxTop = work.minY + (cardY + headerH - 58.0) * sy
        let mapPxW = dMax(40.0, mapPxRight - mapPxLeft)
        let vpScale = dMin(mapPxW / 228.0, mapPxH / 220.0)
        let riderX = (mapPxLeft + mapPxRight) * 0.5
        let riderY = mapPxTop + mapPxH * 0.718
        let isActive = nav.status == NavigationStatus.navigating
            || nav.status == NavigationStatus.rerouting
            || nav.status == NavigationStatus.arrived
            || nav.status == NavigationStatus.planning
        let heading = nav.isNorthUp ? 0.0 : ((nav.hasMapBackdrop || isActive) ? nav.mapHeadingDeg : ctx.s.headingDegrees)
        let riderHeading = (nav.hasMapBackdrop || isActive) ? nav.riderHeadingDeg : ctx.s.headingDegrees
        let arrowRotDeg = nav.isNorthUp ? riderHeading : 0.0

        canvas.fillRect(rect: DashRect(x: mapPxLeft - 40.0, y: mapPxTop - 4.0, width: mapPxW + 80.0, height: mapPxH + 8.0),
            color: rgba(18.0, 14.0, 28.0))

        if nav.hasMapBackdrop {
            let tilePx = dMax(256.0, nav.mapBackdropTilePx)
            let drawSize = tilePx * dMax(0.25, nav.mapBackdropScale) * vpScale
            let anchorX = 0.5 + nav.mapBackdropOffsetX / tilePx
            let anchorY = 0.5 + nav.mapBackdropOffsetY / tilePx
            canvas.drawImage(name: "__nav_map_backdrop", cx: riderX, cy: riderY, width: drawSize, height: drawSize,
                anchorX: anchorX, anchorY: anchorY, rotationDeg: -heading, alpha: 0.95)
            canvas.fillRect(rect: DashRect(x: mapPxLeft - 40.0, y: mapPxTop - 4.0, width: mapPxW + 80.0, height: mapPxH + 8.0),
                color: rgba(8.0, 5.0, 16.0, 0.14))
        } else {
            // Degraded radar rings only (no fake street geometry).
            for rIndex in 1..<4 {
                let rad = toDouble(rIndex) * 52.0 * vpScale
                canvas.drawArc(cx: riderX, cy: riderY, radius: rad, startDeg: 0.0, endDeg: 360.0,
                    color: rgba(249.0, 237.0, 212.0, 0.11), lineWidth: dMax(1.0, 1.3 * vpScale), cap: DashLineCap.butt)
            }
        }

        if isActive {
            sixNavRoute(canvas: canvas, nav: nav, riderX: riderX, riderY: riderY, scale: vpScale)
        }
        let arrowSize = dMax(24.0, 42.0 * vpScale)
        sixIconRider(canvas: canvas, x: riderX - arrowSize * 0.5, y: riderY - arrowSize * 0.5,
            size: arrowSize, iconAspect: 1.0, headingDeg: arrowRotDeg)

        // Subtle North indicator.
        let northRad = (-heading - 90.0) * DASH_PI / 180.0
        let nx = dClamp(riderX + dCos(northRad) * 62.0 * vpScale, mapPxLeft + 18.0 * vpScale, mapPxRight - 18.0 * vpScale)
        let ny = dClamp(riderY + dSin(northRad) * 44.0 * vpScale, mapPxTop + 18.0 * vpScale, mapPxTop + mapPxH - 18.0 * vpScale)
        canvas.drawText(text: "N", x: nx, y: ny, size: dMax(10.0, 13.0 * vpScale), weight: DashFontWeight.heavy,
            color: rgba(255.0, 95.0, 118.0, 0.90), align: DashTextAlign.center, glowColor: rgba(0.0, 0.0, 0.0, 0.85))

        if !nav.hasMapBackdrop {
            let badgeW = dMax(74.0, 96.0 * vpScale)
            let badgeH = dMax(18.0, 24.0 * vpScale)
            let badgeX = mapPxRight - badgeW - 10.0 * vpScale
            let badgeY = mapPxTop + 8.0 * vpScale
            let pill = DashPath()
            pill.addRoundedRect(DashRect(x: badgeX, y: badgeY, width: badgeW, height: badgeH), badgeH * 0.5)
            canvas.fillPath(path: pill, color: rgba(27.0, 13.0, 32.0, 0.84))
            canvas.strokePath(path: pill, color: rgba(249.0, 237.0, 212.0, 0.34), lineWidth: 1.0, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
            canvas.drawText(text: "底图未加载", x: badgeX + badgeW * 0.5, y: badgeY + badgeH * 0.5,
                size: dMax(10.0, 12.5 * vpScale), weight: DashFontWeight.bold, color: rgba(249.0, 237.0, 212.0, 0.88), align: DashTextAlign.center)
        }
        canvas.restore()

        canvas.drawLine(x1: cardX + 22.0, y1: cardY + headerH, x2: cardX + cardW - 16.0, y2: cardY + headerH,
            color: rgba(249.0, 237.0, 212.0, 0.42), width: 1.8, cap: DashLineCap.butt)
        sixNavHeader(canvas: canvas, nav: nav, cardX: cardX, cardY: cardY, cardW: cardW, iconAspect: iconAspect)
    }
    canvas.restore()

    let remaining = sixNavRemainingText(nav)
    if strLen(remaining) > 0 {
        sixText(canvas: canvas, text: remaining, x: cardX + 10.0, y: cardY + cardH + 17.0,
            size: 21.0, span: cardW - 22.0, color: sixCream())
    }
}

public func drawSixStarsAliveTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    let ctx = beginReactiveThemeFrame(themeKey: "sixstars_alive", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let sp = ctx.screen
    let work = stage.workRect
    let keepsRightBottom = sp.floatingAnchor == KeepoutAnchor.bottomRight
    let deckRight = keepsRightBottom ? stage.lowerRightSlot.rect.maxX : work.maxX
    let sx = dMax(1.0, deckRight - work.minX) / 1024.0
    let sy = work.height / 542.0

    let upper = stage.upperFreeRect
    let artLeft = (upper.minX - work.minX) / sx
    let artRight = (upper.maxX - work.minX) / sx
    let art = DashRect(x: artLeft, y: 58.0, width: artRight - artLeft, height: 397.0)
    let iconAspect = sx / sy
    let navActive = ctx.signals.isNavActive
    let navMirrored = sp.floatingAnchor == KeepoutAnchor.topLeft
    aliveUpdateMk2Session(s: s, gear: s.vehicleGear)
    let activeGearLabel = aliveResolvedGearLabel(s.vehicleGear, s: s)
    let scene = aliveSceneID(activeGearLabel)
    let level = aliveStarLevel(scene)
    let coastalGear = aliveIsCoastalGear(activeGearLabel)
    aliveUpdate(ctx: ctx, scene: scene, coastalGear: coastalGear)
    let phase = ctx.now
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height), color: rgba(27.0, 13.0, 32.0))
    canvas.save()
    canvas.translate(dx: work.minX, dy: work.minY - 58.0 * sy)
    canvas.scale(sx: sx, sy: sy)
    let fullArt = DashRect(x: -work.minX / sx, y: 58.0 - work.minY / sy, width: sp.width / sx, height: 397.0 + work.minY / sy)
    aliveArt(canvas: canvas, visible: fullArt, art: art, iconAspect: iconAspect, navDockedLeft: stage.navDockedLeft,
        navActive: navActive, phase: phase)
    // The original deck shape is art. Fill beneath it before applying the readout mask.
    if navActive {
        sixNavDeck(canvas: canvas, mirrored: navMirrored)
    } else {
        sixDeck(canvas: canvas)
    }
    canvas.restore()
    aliveAlarmEdges(canvas: canvas, width: sp.width, height: sp.height)

    canvas.save()
    canvas.clipOutKeepouts()
    canvas.translate(dx: work.minX, dy: work.minY - 58.0 * sy)
    canvas.scale(sx: sx, sy: sy)

    let cardW = 376.0
    let cardH = 324.0
    let cardY = 88.0
    let cardX = navMirrored ? (1006.0 - cardW) : 16.0
    if navActive {
        let nav = ctx.effectiveNav
        sixNavBigCard(canvas: canvas, ctx: ctx, nav: nav, cardX: cardX, cardY: cardY, cardW: cardW, cardH: cardH,
            work: work, sx: sx, sy: sy, iconAspect: iconAspect)
    }
    let navClearLeft = navMirrored ? (art.minX + 10.0) : (cardX + cardW + 14.0)
    let navClearRight = navMirrored ? (cardX - 14.0) : (art.maxX - 10.0)
    aliveWantedRow(canvas: canvas, top: art, iconAspect: iconAspect, isCompact: ctx.metrics.isCompactScreen,
        level: level, coastalGear: coastalGear, screenCenter: (sp.width * 0.5 - work.minX) / sx, navActive: navActive,
        navDockedLeft: !navMirrored, navClearLeft: navClearLeft, navClearRight: navClearRight)

    if navActive {
        canvas.save()
        if navMirrored {
            canvas.translate(dx: 25.0, dy: 132.0)
            canvas.scale(sx: 0.71, sy: 0.71)
        } else {
            canvas.translate(dx: 228.0, dy: 96.0)
            canvas.scale(sx: 0.78, sy: 0.78)
        }
        sixSpeed(canvas: canvas, kmh: s.speedKmh)
        canvas.restore()
        sixNavPeakSpeed(canvas: canvas, maxSpeedKmh: s.maxSpeedKmh, x: navMirrored ? 282.0 : 440.0)
    } else {
        canvas.save()
        if sp.floatingAnchor == KeepoutAnchor.topLeft {
            canvas.translate(dx: 52.0, dy: 17.0)
            canvas.scale(sx: 0.96, sy: 0.96)
        }
        sixSpeed(canvas: canvas, kmh: s.speedKmh)
        canvas.restore()
        sixPeakSpeed(canvas: canvas, maxSpeedKmh: s.maxSpeedKmh)
    }
    sixLoad(canvas: canvas, ctx: ctx, iconAspect: iconAspect)
    sixFooter(canvas: canvas, ctx: ctx, iconAspect: iconAspect)
    canvas.restore()
}

private func sixIconNitroCircle(canvas: DashCanvas, mix: Double) {
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 30.5, color: rgba(119.0, 24.0, 43.0, mix))
    canvas.drawArc(cx: 32.0, cy: 32.0, radius: 30.5, startDeg: 0.0, endDeg: 360.0, color: rgba(18.0, 9.0, 16.0, mix), lineWidth: 2.4, cap: DashLineCap.butt)
}

private func sixIconNitroHanger(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double, mix: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    sixIconNitroCircle(canvas: canvas, mix: mix)
    let p = DashPath()
    p.moveTo(27.1, 18.8)
    p.quadTo(27.20, 15.16, 29.25, 13.57)
    p.quadTo(31.30, 11.99, 34.10, 13.00)
    p.quadTo(37.17, 14.27, 37.44, 17.12)
    p.quadTo(37.71, 19.98, 35.30, 22.60)
    p.quadTo(33.52, 24.41, 32.75, 25.94)
    p.quadTo(31.98, 27.47, 32.00, 29.50)
    p.lineTo(47.5, 41.8)
    p.quadTo(50.8, 44.5, 47.0, 47.0)
    p.lineTo(17.0, 47.0)
    p.quadTo(13.2, 44.5, 16.5, 41.8)
    p.lineTo(32.0, 29.5)
    canvas.strokePath(path: p, color: rgba(242.0, 229.0, 224.0, mix), lineWidth: 4.6, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}

private func sixIconNitroPerson(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double, mix: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    sixIconNitroCircle(canvas: canvas, mix: mix)
    let p = DashPath()
    p.moveTo(32.0, 12.6)
    p.quadTo(26.03, 12.77, 23.25, 16.70)
    p.quadTo(20.47, 20.63, 20.50, 26.20)
    p.quadTo(20.64, 31.64, 23.24, 35.56)
    p.quadTo(25.83, 39.48, 29.20, 41.40)
    p.quadTo(32.0, 43.2, 34.8, 41.4)
    p.quadTo(38.17, 39.48, 40.76, 35.56)
    p.quadTo(43.36, 31.64, 43.50, 26.20)
    p.quadTo(43.53, 20.63, 40.75, 16.70)
    p.quadTo(37.97, 12.77, 32.00, 12.60)
    p.close()
    p.moveTo(20.7, 47.6)
    p.quadTo(20.7, 44.3, 25.8, 43.8)
    p.lineTo(29.0, 43.5)
    p.quadTo(32.0, 45.3, 35.0, 43.5)
    p.lineTo(38.2, 43.8)
    p.quadTo(43.3, 44.3, 43.3, 47.6)
    p.lineTo(43.3, 49.8)
    p.lineTo(20.7, 49.8)
    p.close()
    canvas.fillPath(path: p, color: rgba(242.0, 229.0, 224.0, mix))
    canvas.restore()
}

private func sixIconNitroCar(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double, mix: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    sixIconNitroCircle(canvas: canvas, mix: mix)
    let p = DashPath()
    p.moveTo(14.0, 44.0)
    p.lineTo(14.0, 27.0)
    p.quadTo(14.0, 22.7, 18.0, 19.3)
    p.lineTo(23.0, 15.6)
    p.quadTo(24.6, 14.2, 27.5, 14.2)
    p.lineTo(36.5, 14.2)
    p.quadTo(39.4, 14.2, 41.0, 15.6)
    p.lineTo(46.0, 19.3)
    p.quadTo(50.0, 22.7, 50.0, 27.0)
    p.lineTo(50.0, 44.5)
    p.quadTo(50.0, 48.0, 47.3, 48.0)
    p.lineTo(42.7, 43.4)
    p.quadTo(41.5, 42.2, 39.3, 42.2)
    p.lineTo(24.7, 42.2)
    p.quadTo(22.5, 42.2, 21.3, 43.4)
    p.lineTo(16.7, 48.0)
    p.quadTo(14.0, 48.0, 14.0, 44.0)
    p.close()
    p.moveTo(19.0, 26.2)
    p.lineTo(22.6, 20.5)
    p.quadTo(24.3, 18.4, 27.3, 18.4)
    p.lineTo(36.7, 18.4)
    p.quadTo(39.7, 18.4, 41.4, 20.5)
    p.lineTo(45.0, 26.2)
    p.close()
    p.moveTo(16.8, 33.5)
    p.lineTo(21.4, 33.5)
    p.lineTo(21.4, 28.9)
    p.lineTo(24.0, 28.9)
    p.lineTo(24.0, 37.5)
    p.lineTo(16.8, 37.5)
    p.close()
    p.moveTo(47.2, 33.5)
    p.lineTo(42.6, 33.5)
    p.lineTo(42.6, 28.9)
    p.lineTo(40.0, 28.9)
    p.lineTo(40.0, 37.5)
    p.lineTo(47.2, 37.5)
    p.close()
    canvas.clipPath(path: p, evenOdd: true)
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 64.0, height: 64.0), color: rgba(242.0, 229.0, 224.0, mix))
    canvas.restore()
}

public func drawSixStarsAliveNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    // Only the unlimited strobe mode uses the host overlay. The finite delay is
    // the duration of the theme's own warning phase, starting at ignition.
    if ctx.s.nitro.strobeDelaySec > 3.05 {
        drawDefaultNitroEffect(canvas: canvas, ctx: ctx)
    }
}

// Use a square physical icon footprint even when the responsive deck uses unequal axes.
private func sixIconTransform(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    let w = size * dMin(1.0, 1.0 / iconAspect)
    let h = size * dMin(1.0, iconAspect)
    canvas.translate(dx: x + (size - w) * 0.5, dy: y + (size - h) * 0.5)
    canvas.scale(sx: w / 64.0, sy: h / 64.0)
}

// MARK: - Vector geometry from HUD_overlay.svg and the SIX STARS icon kit
private func sixDeck(canvas: DashCanvas) {
    let shape0 = DashPath()
    shape0.moveTo(0.0, 331.0)
    shape0.lineTo(228.0, 331.0)
    shape0.lineTo(302.0, 265.0)
    shape0.quadTo(306.0, 263.0, 314.0, 263.0)
    shape0.lineTo(624.0, 263.0)
    shape0.lineTo(643.0, 271.0)
    shape0.lineTo(666.0, 298.0)
    shape0.lineTo(666.0, 306.0)
    shape0.lineTo(653.0, 340.0)
    shape0.lineTo(752.0, 348.0)
    shape0.lineTo(800.0, 404.0)
    shape0.lineTo(1024.0, 404.0)
    shape0.lineTo(1024.0, 600.0)
    shape0.lineTo(0.0, 600.0)
    shape0.lineTo(0.0, 331.0)
    shape0.close()
    canvas.fillPath(path: shape0, color: rgba(27.0, 13.0, 32.0))
}

private func sixSpeedTrim(canvas: DashCanvas) {
    let shape1 = DashPath()
    shape1.moveTo(698.0, 371.67)
    shape1.lineTo(696.67, 370.33)
    shape1.lineTo(695.33, 369.67)
    shape1.lineTo(692.33, 369.67)
    shape1.lineTo(691.33, 370.33)
    shape1.lineTo(690.33, 370.33)
    shape1.lineTo(687.67, 372.33)
    shape1.lineTo(687.33, 372.33)
    shape1.lineTo(685.67, 370.33)
    shape1.lineTo(685.0, 370.33)
    shape1.lineTo(684.33, 369.67)
    shape1.lineTo(681.0, 369.67)
    shape1.lineTo(680.0, 370.33)
    shape1.lineTo(679.33, 370.33)
    shape1.lineTo(677.67, 371.67)
    shape1.lineTo(676.67, 371.33)
    shape1.lineTo(677.0, 370.33)
    shape1.lineTo(676.33, 370.0)
    shape1.lineTo(671.67, 370.0)
    shape1.lineTo(671.0, 370.67)
    shape1.lineTo(671.0, 371.67)
    shape1.lineTo(669.33, 376.0)
    shape1.lineTo(669.33, 377.0)
    shape1.lineTo(668.67, 378.33)
    shape1.lineTo(668.0, 381.67)
    shape1.lineTo(667.33, 382.67)
    shape1.lineTo(666.67, 386.0)
    shape1.lineTo(665.33, 389.0)
    shape1.lineTo(671.0, 389.0)
    shape1.lineTo(671.33, 388.67)
    shape1.lineTo(672.0, 385.67)
    shape1.lineTo(672.67, 384.67)
    shape1.lineTo(672.67, 383.67)
    shape1.lineTo(675.33, 376.0)
    shape1.lineTo(677.33, 374.33)
    shape1.lineTo(679.67, 374.33)
    shape1.lineTo(680.67, 375.33)
    shape1.lineTo(680.67, 377.33)
    shape1.lineTo(680.0, 378.67)
    shape1.lineTo(680.0, 379.67)
    shape1.lineTo(679.33, 380.67)
    shape1.lineTo(679.33, 381.67)
    shape1.lineTo(678.67, 383.0)
    shape1.lineTo(678.67, 384.0)
    shape1.lineTo(677.0, 389.0)
    shape1.lineTo(678.33, 389.0)
    shape1.lineTo(678.67, 389.33)
    shape1.lineTo(679.33, 389.0)
    shape1.lineTo(681.0, 389.0)
    shape1.lineTo(681.67, 389.33)
    shape1.lineTo(682.67, 388.67)
    shape1.lineTo(683.33, 385.67)
    shape1.lineTo(684.0, 384.67)
    shape1.lineTo(684.0, 383.67)
    shape1.lineTo(684.67, 382.33)
    shape1.lineTo(684.67, 381.33)
    shape1.lineTo(686.0, 378.33)
    shape1.lineTo(686.0, 377.33)
    shape1.lineTo(686.67, 376.0)
    shape1.lineTo(687.67, 375.0)
    shape1.lineTo(689.0, 374.33)
    shape1.lineTo(690.67, 374.33)
    shape1.lineTo(691.67, 375.33)
    shape1.lineTo(692.0, 376.67)
    shape1.lineTo(691.0, 379.0)
    shape1.lineTo(691.0, 380.0)
    shape1.lineTo(690.33, 381.33)
    shape1.lineTo(689.67, 384.67)
    shape1.lineTo(689.0, 385.67)
    shape1.lineTo(688.0, 389.0)
    shape1.lineTo(693.67, 389.0)
    shape1.lineTo(698.0, 375.67)
    shape1.lineTo(698.0, 374.0)
    shape1.lineTo(698.33, 373.67)
    shape1.lineTo(698.0, 371.67)
    shape1.close()
    shape1.moveTo(719.0, 362.0)
    shape1.lineTo(714.67, 362.0)
    shape1.lineTo(714.0, 362.67)
    shape1.lineTo(709.67, 370.0)
    shape1.lineTo(707.67, 372.67)
    shape1.lineTo(707.33, 373.67)
    shape1.lineTo(706.33, 374.67)
    shape1.lineTo(706.0, 375.67)
    shape1.lineTo(703.67, 378.67)
    shape1.lineTo(703.0, 380.33)
    shape1.lineTo(698.33, 387.0)
    shape1.lineTo(698.0, 388.0)
    shape1.lineTo(696.67, 389.67)
    shape1.lineTo(696.67, 390.33)
    shape1.lineTo(701.0, 390.33)
    shape1.lineTo(701.33, 389.33)
    shape1.lineTo(716.33, 366.67)
    shape1.lineTo(719.0, 362.0)
    shape1.close()
    shape1.moveTo(722.67, 361.0)
    shape1.lineTo(722.0, 362.0)
    shape1.lineTo(721.67, 364.33)
    shape1.lineTo(721.0, 365.33)
    shape1.lineTo(721.0, 366.33)
    shape1.lineTo(720.33, 367.33)
    shape1.lineTo(720.33, 368.33)
    shape1.lineTo(719.67, 369.33)
    shape1.lineTo(719.67, 370.33)
    shape1.lineTo(718.33, 374.33)
    shape1.lineTo(717.67, 375.33)
    shape1.lineTo(717.0, 378.67)
    shape1.lineTo(716.33, 379.67)
    shape1.lineTo(716.33, 380.67)
    shape1.lineTo(714.67, 385.0)
    shape1.lineTo(714.67, 386.0)
    shape1.lineTo(713.67, 389.0)
    shape1.lineTo(718.67, 389.0)
    shape1.lineTo(719.0, 389.33)
    shape1.lineTo(719.67, 389.0)
    shape1.lineTo(719.67, 388.33)
    shape1.lineTo(721.0, 385.33)
    shape1.lineTo(721.0, 384.33)
    shape1.lineTo(721.67, 383.33)
    shape1.lineTo(721.67, 382.33)
    shape1.lineTo(722.33, 381.33)
    shape1.lineTo(722.33, 380.33)
    shape1.lineTo(723.0, 379.33)
    shape1.lineTo(723.33, 377.33)
    shape1.lineTo(725.33, 375.0)
    shape1.lineTo(726.0, 375.0)
    shape1.lineTo(726.67, 374.33)
    shape1.lineTo(728.33, 374.33)
    shape1.lineTo(729.0, 374.67)
    shape1.lineTo(730.0, 376.0)
    shape1.lineTo(730.0, 377.0)
    shape1.lineTo(726.0, 389.0)
    shape1.lineTo(732.0, 389.0)
    shape1.lineTo(732.33, 387.0)
    shape1.lineTo(733.0, 386.0)
    shape1.lineTo(733.0, 385.0)
    shape1.lineTo(733.67, 384.0)
    shape1.lineTo(733.67, 383.0)
    shape1.lineTo(734.33, 382.0)
    shape1.lineTo(734.33, 381.0)
    shape1.lineTo(735.67, 377.67)
    shape1.lineTo(735.67, 376.67)
    shape1.lineTo(736.33, 375.67)
    shape1.lineTo(736.33, 374.0)
    shape1.lineTo(736.67, 373.67)
    shape1.lineTo(736.33, 373.33)
    shape1.lineTo(736.33, 372.0)
    shape1.lineTo(735.67, 371.0)
    shape1.lineTo(734.67, 370.33)
    shape1.lineTo(732.67, 369.67)
    shape1.lineTo(730.67, 369.67)
    shape1.lineTo(729.33, 370.33)
    shape1.lineTo(728.33, 370.33)
    shape1.lineTo(727.67, 371.0)
    shape1.lineTo(727.0, 371.0)
    shape1.lineTo(726.0, 371.67)
    shape1.lineTo(725.33, 371.0)
    shape1.lineTo(727.33, 365.33)
    shape1.lineTo(727.33, 364.33)
    shape1.lineTo(728.0, 363.33)
    shape1.lineTo(728.33, 361.33)
    shape1.lineTo(728.0, 361.0)
    shape1.lineTo(722.67, 361.0)
    shape1.close()
    shape1.moveTo(652.0, 361.0)
    shape1.lineTo(642.67, 389.0)
    shape1.lineTo(646.33, 389.0)
    shape1.lineTo(646.67, 389.33)
    shape1.lineTo(648.33, 389.33)
    shape1.lineTo(649.0, 389.0)
    shape1.lineTo(650.33, 384.33)
    shape1.lineTo(652.0, 382.67)
    shape1.lineTo(653.67, 381.67)
    shape1.lineTo(654.67, 382.33)
    shape1.lineTo(656.0, 388.67)
    shape1.lineTo(656.67, 389.33)
    shape1.lineTo(657.0, 389.0)
    shape1.lineTo(658.0, 389.33)
    shape1.lineTo(658.67, 389.0)
    shape1.lineTo(662.67, 389.0)
    shape1.lineTo(662.33, 387.0)
    shape1.lineTo(661.67, 385.67)
    shape1.lineTo(661.67, 384.67)
    shape1.lineTo(660.33, 381.33)
    shape1.lineTo(660.33, 380.33)
    shape1.lineTo(659.33, 377.33)
    shape1.lineTo(667.67, 370.33)
    shape1.lineTo(666.67, 370.33)
    shape1.lineTo(666.33, 370.0)
    shape1.lineTo(661.67, 370.0)
    shape1.lineTo(659.33, 371.67)
    shape1.lineTo(654.0, 376.67)
    shape1.lineTo(653.33, 376.67)
    shape1.lineTo(653.0, 376.0)
    shape1.lineTo(654.0, 374.0)
    shape1.lineTo(654.0, 373.0)
    shape1.lineTo(654.67, 372.0)
    shape1.lineTo(654.67, 371.0)
    shape1.lineTo(655.33, 370.0)
    shape1.lineTo(655.33, 369.0)
    shape1.lineTo(656.0, 368.0)
    shape1.lineTo(656.0, 367.0)
    shape1.lineTo(656.67, 366.0)
    shape1.lineTo(656.67, 365.0)
    shape1.lineTo(658.0, 361.0)
    shape1.lineTo(652.0, 361.0)
    shape1.close()
    canvas.fillPath(path: shape1, color: rgba(249.0, 237.0, 212.0))
    let shape2 = DashPath()
    shape2.moveTo(626.0, 421.0)
    shape2.lineTo(644.0, 403.0)
    shape2.lineTo(668.0, 403.0)
    shape2.lineTo(649.0, 421.0)
    shape2.lineTo(626.0, 421.0)
    shape2.close()
    canvas.fillPath(path: shape2, color: rgba(255.0, 56.0, 120.0))
    let shape3 = DashPath()
    shape3.moveTo(657.0, 421.0)
    shape3.lineTo(676.0, 403.0)
    shape3.lineTo(700.0, 403.0)
    shape3.lineTo(681.0, 421.0)
    shape3.lineTo(657.0, 421.0)
    shape3.close()
    canvas.fillPath(path: shape3, color: rgba(255.0, 117.0, 73.0))
    let shape4 = DashPath()
    shape4.moveTo(689.0, 421.0)
    shape4.lineTo(709.0, 403.0)
    shape4.lineTo(733.0, 403.0)
    shape4.lineTo(714.0, 421.0)
    shape4.lineTo(689.0, 421.0)
    shape4.close()
    canvas.fillPath(path: shape4, color: rgba(255.0, 206.0, 33.0))
}

private func sixGearCut(canvas: DashCanvas, pulse: Double) {
    let shape8 = DashPath()
    shape8.moveTo(327.0, 533.0)
    shape8.quadTo(330.0, 528.0, 337.0, 528.0)
    shape8.lineTo(388.0, 528.0)
    shape8.quadTo(393.0, 528.0, 390.0, 534.0)
    shape8.lineTo(376.0, 559.0)
    shape8.quadTo(374.0, 565.0, 367.0, 565.0)
    shape8.lineTo(320.0, 565.0)
    shape8.quadTo(314.0, 565.0, 318.0, 559.0)
    shape8.lineTo(327.0, 533.0)
    shape8.close()
    canvas.fillPath(path: shape8, color: rgba(255.0, 87.0, 125.0))
    if pulse > 0.006 {
        canvas.strokePath(path: shape8, color: rgba(255.0, 227.0, 239.0, 0.78 * pulse),
            lineWidth: 1.4 + 0.8 * pulse, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    }
}

private func sixBatteryOutline(canvas: DashCanvas) {
    let path = DashPath()
    path.moveTo(78.67, 489.0)
    path.lineTo(79.67, 491.0)
    path.lineTo(82.67, 493.0)
    path.lineTo(222.0, 493.0)
    path.lineTo(225.67, 491.0)
    path.lineTo(227.33, 488.67)
    path.lineTo(228.67, 486.0)
    path.lineTo(228.67, 485.33)
    path.lineTo(232.0, 479.0)
    path.lineTo(232.0, 478.33)
    path.lineTo(232.67, 477.67)
    path.lineTo(234.0, 475.0)
    path.lineTo(234.0, 474.33)
    path.lineTo(234.67, 473.67)
    path.lineTo(237.67, 467.33)
    path.lineTo(238.33, 465.33)
    path.lineTo(238.33, 462.33)
    path.lineTo(237.0, 459.67)
    path.lineTo(235.33, 458.33)
    path.lineTo(234.67, 458.33)
    path.lineTo(233.67, 457.67)
    path.lineTo(94.67, 457.67)
    path.lineTo(92.0, 459.0)
    path.lineTo(89.67, 461.67)
    path.lineTo(89.67, 462.33)
    path.lineTo(89.0, 463.0)
    path.lineTo(89.0, 463.67)
    path.lineTo(84.67, 472.0)
    path.lineTo(84.67, 472.67)
    path.lineTo(83.33, 475.0)
    path.lineTo(83.33, 475.67)
    path.lineTo(82.67, 476.33)
    path.lineTo(82.67, 477.0)
    path.lineTo(82.0, 477.67)
    path.lineTo(82.0, 478.33)
    path.lineTo(81.33, 479.0)
    path.lineTo(81.33, 479.67)
    path.lineTo(80.0, 482.0)
    path.lineTo(80.0, 482.67)
    path.lineTo(78.67, 485.33)
    path.lineTo(78.67, 489.0)
    path.close()
    path.moveTo(82.67, 487.33)
    path.lineTo(82.67, 485.33)
    path.lineTo(83.33, 484.33)
    path.lineTo(83.33, 483.67)
    path.lineTo(84.0, 483.0)
    path.lineTo(84.0, 482.33)
    path.lineTo(84.67, 481.67)
    path.lineTo(88.33, 474.33)
    path.lineTo(88.33, 473.67)
    path.lineTo(89.67, 471.33)
    path.lineTo(89.67, 470.67)
    path.lineTo(90.33, 470.0)
    path.lineTo(90.33, 469.33)
    path.lineTo(91.0, 468.67)
    path.lineTo(91.0, 468.0)
    path.lineTo(91.67, 467.33)
    path.lineTo(91.67, 466.67)
    path.lineTo(92.33, 466.0)
    path.lineTo(92.33, 465.33)
    path.lineTo(94.33, 462.67)
    path.lineTo(96.33, 461.67)
    path.lineTo(231.33, 461.67)
    path.lineTo(232.67, 462.33)
    path.lineTo(233.67, 463.67)
    path.lineTo(233.67, 466.33)
    path.lineTo(226.67, 480.33)
    path.lineTo(226.67, 481.0)
    path.lineTo(226.0, 481.67)
    path.lineTo(226.0, 482.33)
    path.lineTo(224.0, 486.33)
    path.lineTo(221.0, 489.0)
    path.lineTo(84.33, 489.0)
    path.lineTo(83.67, 488.67)
    path.lineTo(82.67, 487.33)
    path.close()
    canvas.save()
    canvas.clipPath(path: path, evenOdd: true)
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 600.0), color: sixCream())
    canvas.restore()
}

private func sixDigit(canvas: DashCanvas, digit: Int) {
    let path = DashPath()
    if digit == 0 {
        path.moveTo(113.72, 0.0)
        path.lineTo(168.12, 0.0)
        path.quadTo(214.02, 0.0, 200.58, 34.06)
        path.lineTo(163.14, 128.94)
        path.quadTo(149.7, 163.0, 103.8, 163.0)
        path.lineTo(49.4, 163.0)
        path.quadTo(3.5, 163.0, 16.94, 128.94)
        path.lineTo(54.38, 34.06)
        path.quadTo(67.82, 0.0, 113.72, 0.0)
        path.close()
        path.moveTo(110.96, 32.84)
        path.lineTo(72.56, 130.16)
        path.lineTo(106.56, 130.16)
        path.lineTo(144.96, 32.84)
        path.lineTo(110.96, 32.84)
        path.close()
    } else if digit == 1 {
        path.moveTo(127.32, 0.0)
        path.lineTo(178.32, 0.0)
        path.lineTo(126.48, 131.37)
        path.lineTo(157.08, 131.37)
        path.lineTo(144.6, 163.0)
        path.lineTo(18.8, 163.0)
        path.lineTo(31.28, 131.37)
        path.lineTo(72.08, 131.37)
        path.lineTo(106.16, 45.01)
        path.lineTo(59.34, 55.96)
        path.lineTo(73.26, 20.68)
        path.lineTo(127.32, 0.0)
        path.close()
    } else if digit == 2 {
        path.moveTo(51.98, 40.14)
        path.quadTo(67.82, 0.0, 120.52, 0.0)
        path.lineTo(166.42, 0.0)
        path.quadTo(214.02, 0.0, 200.1, 35.28)
        path.lineTo(188.1, 65.69)
        path.quadTo(181.38, 82.72, 150.6, 96.1)
        path.lineTo(73.04, 128.94)
        path.lineTo(163.14, 128.94)
        path.lineTo(149.7, 163.0)
        path.lineTo(1.8, 163.0)
        path.lineTo(18.6, 120.43)
        path.lineTo(128.86, 69.34)
        path.lineTo(142.78, 34.06)
        path.lineTo(108.78, 34.06)
        path.lineTo(101.58, 52.31)
        path.lineTo(47.18, 52.31)
        path.lineTo(51.98, 40.14)
        path.close()
    } else if digit == 3 {
        path.moveTo(55.6, 35.28)
        path.quadTo(69.52, 0.0, 118.82, 0.0)
        path.lineTo(164.72, 0.0)
        path.quadTo(214.02, 0.0, 200.1, 35.28)
        path.lineTo(191.94, 55.96)
        path.quadTo(185.22, 72.99, 163.64, 80.28)
        path.quadTo(180.68, 88.8, 173.96, 105.83)
        path.lineTo(164.84, 128.94)
        path.quadTo(151.4, 163.0, 103.8, 163.0)
        path.lineTo(49.4, 163.0)
        path.quadTo(1.8, 163.0, 14.76, 130.16)
        path.lineTo(21.96, 111.91)
        path.lineTo(76.36, 111.91)
        path.lineTo(69.64, 128.94)
        path.lineTo(108.74, 128.94)
        path.lineTo(121.22, 97.31)
        path.lineTo(88.92, 97.31)
        path.lineTo(101.4, 65.69)
        path.lineTo(133.7, 65.69)
        path.lineTo(146.18, 34.06)
        path.lineTo(110.48, 34.06)
        path.lineTo(104.24, 49.87)
        path.lineTo(49.84, 49.87)
        path.lineTo(55.6, 35.28)
        path.close()
    } else if digit == 4 {
        path.moveTo(211.0, 0.33)
        path.lineTo(146.33, 0.33)
        path.lineTo(145.0, 1.0)
        path.lineTo(138.67, 5.33)
        path.lineTo(136.67, 6.33)
        path.lineTo(133.67, 8.67)
        path.lineTo(132.67, 9.0)
        path.lineTo(131.67, 10.0)
        path.lineTo(129.0, 11.33)
        path.lineTo(122.0, 16.33)
        path.lineTo(120.33, 17.0)
        path.lineTo(101.0, 30.0)
        path.lineTo(100.0, 30.33)
        path.lineTo(91.33, 36.33)
        path.lineTo(85.0, 40.0)
        path.lineTo(84.0, 41.0)
        path.lineTo(83.0, 41.33)
        path.lineTo(76.33, 46.0)
        path.lineTo(75.33, 46.33)
        path.lineTo(59.0, 57.33)
        path.lineTo(57.33, 58.0)
        path.lineTo(50.67, 62.67)
        path.lineTo(48.67, 63.67)
        path.lineTo(47.67, 64.67)
        path.lineTo(46.67, 65.0)
        path.lineTo(40.0, 69.67)
        path.lineTo(38.33, 70.33)
        path.lineTo(37.33, 71.33)
        path.lineTo(34.67, 72.67)
        path.lineTo(33.67, 73.67)
        path.lineTo(32.67, 74.0)
        path.lineTo(27.0, 78.0)
        path.lineTo(26.0, 78.33)
        path.lineTo(25.0, 79.33)
        path.lineTo(24.0, 79.67)
        path.lineTo(18.0, 83.67)
        path.lineTo(18.0, 84.0)
        path.lineTo(17.33, 84.33)
        path.lineTo(16.67, 86.33)
        path.lineTo(16.0, 87.0)
        path.lineTo(16.0, 88.0)
        path.lineTo(15.33, 88.67)
        path.lineTo(15.33, 89.33)
        path.lineTo(13.33, 93.67)
        path.lineTo(13.0, 95.33)
        path.lineTo(12.33, 96.33)
        path.lineTo(11.67, 99.0)
        path.lineTo(7.0, 110.0)
        path.lineTo(7.0, 111.0)
        path.lineTo(6.33, 112.0)
        path.lineTo(5.67, 114.67)
        path.lineTo(5.0, 115.67)
        path.lineTo(4.67, 117.33)
        path.lineTo(2.67, 121.67)
        path.lineTo(2.67, 122.67)
        path.lineTo(1.33, 125.33)
        path.lineTo(1.33, 126.33)
        path.lineTo(0.67, 127.33)
        path.lineTo(0.67, 128.67)
        path.lineTo(1.33, 129.0)
        path.lineTo(108.0, 129.0)
        path.lineTo(108.67, 129.67)
        path.lineTo(108.33, 131.0)
        path.lineTo(106.67, 134.33)
        path.lineTo(106.33, 136.0)
        path.lineTo(105.33, 137.67)
        path.lineTo(105.33, 138.67)
        path.lineTo(103.33, 143.0)
        path.lineTo(102.67, 145.67)
        path.lineTo(102.0, 146.67)
        path.lineTo(99.67, 153.67)
        path.lineTo(98.33, 156.33)
        path.lineTo(98.33, 157.33)
        path.lineTo(96.33, 161.67)
        path.lineTo(96.33, 163.0)
        path.lineTo(150.67, 163.0)
        path.lineTo(151.33, 162.33)
        path.lineTo(151.33, 161.67)
        path.lineTo(154.0, 155.67)
        path.lineTo(154.33, 154.0)
        path.lineTo(155.0, 153.0)
        path.lineTo(155.0, 152.33)
        path.lineTo(155.67, 151.33)
        path.lineTo(157.67, 145.67)
        path.lineTo(159.0, 143.33)
        path.lineTo(159.0, 142.67)
        path.lineTo(159.67, 141.67)
        path.lineTo(159.67, 141.0)
        path.lineTo(160.33, 140.0)
        path.lineTo(160.33, 139.33)
        path.lineTo(161.0, 138.33)
        path.lineTo(161.0, 137.67)
        path.lineTo(161.67, 136.67)
        path.lineTo(161.67, 136.0)
        path.lineTo(163.33, 132.67)
        path.lineTo(164.33, 129.67)
        path.lineTo(165.0, 129.0)
        path.lineTo(166.0, 128.67)
        path.lineTo(184.0, 128.67)
        path.lineTo(184.33, 128.33)
        path.lineTo(185.67, 124.33)
        path.lineTo(186.33, 123.33)
        path.lineTo(186.33, 122.67)
        path.lineTo(191.67, 110.0)
        path.lineTo(191.67, 109.33)
        path.lineTo(192.67, 107.67)
        path.lineTo(192.67, 107.0)
        path.lineTo(193.33, 106.0)
        path.lineTo(193.33, 105.33)
        path.lineTo(194.0, 104.33)
        path.lineTo(194.0, 103.67)
        path.lineTo(194.67, 102.67)
        path.lineTo(194.67, 102.0)
        path.lineTo(195.33, 101.0)
        path.lineTo(197.33, 95.33)
        path.lineTo(198.33, 93.67)
        path.lineTo(198.33, 93.0)
        path.lineTo(201.0, 87.0)
        path.lineTo(201.0, 86.33)
        path.lineTo(179.67, 86.33)
        path.lineTo(179.0, 85.33)
        path.lineTo(180.0, 82.33)
        path.lineTo(180.67, 81.33)
        path.lineTo(181.33, 78.67)
        path.lineTo(182.67, 76.0)
        path.lineTo(184.33, 70.67)
        path.lineTo(185.67, 68.0)
        path.lineTo(186.33, 65.33)
        path.lineTo(188.33, 61.0)
        path.lineTo(188.33, 60.0)
        path.lineTo(192.0, 51.33)
        path.lineTo(192.67, 48.67)
        path.lineTo(195.33, 42.67)
        path.lineTo(196.0, 40.0)
        path.lineTo(196.67, 39.0)
        path.lineTo(196.67, 38.33)
        path.lineTo(198.67, 34.0)
        path.lineTo(199.0, 32.33)
        path.lineTo(201.0, 28.0)
        path.lineTo(203.67, 20.0)
        path.lineTo(204.67, 18.33)
        path.lineTo(205.0, 16.67)
        path.lineTo(206.0, 15.0)
        path.lineTo(207.33, 10.67)
        path.lineTo(208.0, 9.67)
        path.lineTo(210.0, 3.67)
        path.lineTo(211.33, 1.0)
        path.lineTo(211.0, 0.33)
        path.close()
        path.moveTo(140.67, 44.33)
        path.lineTo(140.33, 46.33)
        path.lineTo(139.67, 47.33)
        path.lineTo(139.33, 49.0)
        path.lineTo(138.0, 51.67)
        path.lineTo(137.0, 55.0)
        path.lineTo(136.0, 56.67)
        path.lineTo(136.0, 57.67)
        path.lineTo(133.33, 63.67)
        path.lineTo(133.33, 64.67)
        path.lineTo(132.67, 65.67)
        path.lineTo(132.67, 66.33)
        path.lineTo(130.0, 72.33)
        path.lineTo(129.67, 74.0)
        path.lineTo(126.33, 81.67)
        path.lineTo(126.33, 82.67)
        path.lineTo(125.67, 83.67)
        path.lineTo(125.67, 84.33)
        path.lineTo(124.33, 86.33)
        path.lineTo(79.67, 86.33)
        path.lineTo(79.0, 85.67)
        path.lineTo(80.33, 84.33)
        path.lineTo(83.67, 82.33)
        path.lineTo(89.0, 78.33)
        path.lineTo(90.0, 78.0)
        path.lineTo(90.33, 77.33)
        path.lineTo(91.33, 77.0)
        path.lineTo(100.33, 71.0)
        path.lineTo(102.67, 69.0)
        path.lineTo(129.67, 51.0)
        path.lineTo(130.67, 50.0)
        path.lineTo(135.67, 46.67)
        path.lineTo(139.33, 44.67)
        path.lineTo(139.67, 44.0)
        path.lineTo(140.67, 44.33)
        path.close()
    } else if digit == 5 {
        path.moveTo(72.92, 0.0)
        path.lineTo(208.92, 0.0)
        path.lineTo(195.48, 34.06)
        path.lineTo(112.18, 34.06)
        path.lineTo(103.06, 57.17)
        path.lineTo(142.16, 57.17)
        path.quadTo(191.46, 57.17, 178.02, 91.23)
        path.lineTo(163.14, 128.94)
        path.quadTo(149.7, 163.0, 102.1, 163.0)
        path.lineTo(49.4, 163.0)
        path.quadTo(3.5, 163.0, 16.46, 130.16)
        path.lineTo(23.66, 111.91)
        path.lineTo(78.06, 111.91)
        path.lineTo(71.34, 128.94)
        path.lineTo(107.04, 128.94)
        path.lineTo(121.92, 91.23)
        path.lineTo(36.92, 91.23)
        path.lineTo(72.92, 0.0)
        path.close()
    } else if digit == 6 {
        path.moveTo(115.42, 0.0)
        path.lineTo(171.52, 0.0)
        path.quadTo(214.02, 0.0, 200.58, 34.06)
        path.lineTo(195.3, 47.44)
        path.lineTo(140.9, 47.44)
        path.lineTo(146.66, 32.84)
        path.lineTo(110.96, 32.84)
        path.lineTo(99.44, 62.04)
        path.lineTo(145.34, 62.04)
        path.quadTo(189.54, 62.04, 176.1, 96.1)
        path.lineTo(163.14, 128.94)
        path.quadTo(149.7, 163.0, 102.1, 163.0)
        path.lineTo(49.4, 163.0)
        path.quadTo(3.5, 163.0, 16.94, 128.94)
        path.lineTo(54.38, 34.06)
        path.quadTo(67.82, 0.0, 115.42, 0.0)
        path.close()
        path.moveTo(86.48, 94.88)
        path.lineTo(72.56, 130.16)
        path.lineTo(106.56, 130.16)
        path.lineTo(120.48, 94.88)
        path.lineTo(86.48, 94.88)
        path.close()
    } else if digit == 7 {
        path.moveTo(66.12, 0.0)
        path.lineTo(214.02, 0.0)
        path.lineTo(201.06, 32.84)
        path.lineTo(90.2, 163.0)
        path.lineTo(30.7, 163.0)
        path.lineTo(144.0, 35.28)
        path.lineTo(52.2, 35.28)
        path.lineTo(66.12, 0.0)
        path.close()
    } else if digit == 8 {
        path.moveTo(221.67, 22.0)
        path.lineTo(201.33, 1.67)
        path.lineTo(200.0, 1.0)
        path.lineTo(186.0, 0.67)
        path.lineTo(185.67, 0.33)
        path.lineTo(148.0, 0.33)
        path.lineTo(147.67, 0.67)
        path.lineTo(128.67, 0.67)
        path.lineTo(128.33, 1.0)
        path.lineTo(94.33, 1.0)
        path.lineTo(94.0, 0.67)
        path.lineTo(91.33, 0.67)
        path.lineTo(91.0, 1.0)
        path.lineTo(89.33, 1.0)
        path.lineTo(86.33, 2.33)
        path.lineTo(84.0, 4.0)
        path.lineTo(81.0, 5.33)
        path.lineTo(78.0, 7.33)
        path.lineTo(77.33, 7.33)
        path.lineTo(75.67, 8.67)
        path.lineTo(71.67, 10.67)
        path.lineTo(69.33, 12.33)
        path.lineTo(68.67, 12.33)
        path.lineTo(68.0, 13.0)
        path.lineTo(64.0, 15.0)
        path.lineTo(62.33, 16.33)
        path.lineTo(61.67, 16.33)
        path.lineTo(60.0, 17.67)
        path.lineTo(53.67, 21.0)
        path.lineTo(51.33, 22.67)
        path.lineTo(50.67, 22.67)
        path.lineTo(48.67, 25.0)
        path.lineTo(47.33, 29.0)
        path.lineTo(46.67, 29.67)
        path.lineTo(46.67, 30.33)
        path.lineTo(45.33, 32.67)
        path.lineTo(45.33, 33.33)
        path.lineTo(43.0, 38.33)
        path.lineTo(41.67, 42.33)
        path.lineTo(40.33, 44.67)
        path.lineTo(38.33, 50.33)
        path.lineTo(37.33, 52.0)
        path.lineTo(36.33, 55.33)
        path.lineTo(35.0, 57.67)
        path.lineTo(34.67, 60.67)
        path.lineTo(50.0, 78.67)
        path.lineTo(49.0, 80.0)
        path.lineTo(45.67, 81.67)
        path.lineTo(45.0, 82.33)
        path.lineTo(44.33, 82.33)
        path.lineTo(42.67, 83.67)
        path.lineTo(42.0, 83.67)
        path.lineTo(40.33, 85.0)
        path.lineTo(39.67, 85.0)
        path.lineTo(37.0, 87.0)
        path.lineTo(36.33, 87.0)
        path.lineTo(20.33, 96.67)
        path.lineTo(18.0, 97.67)
        path.lineTo(16.67, 99.0)
        path.lineTo(14.67, 103.67)
        path.lineTo(13.67, 107.0)
        path.lineTo(13.0, 108.0)
        path.lineTo(13.0, 108.67)
        path.lineTo(12.33, 109.67)
        path.lineTo(12.33, 110.33)
        path.lineTo(11.67, 111.33)
        path.lineTo(11.67, 112.0)
        path.lineTo(11.0, 113.0)
        path.lineTo(11.0, 113.67)
        path.lineTo(10.33, 114.67)
        path.lineTo(10.33, 115.33)
        path.lineTo(9.67, 116.33)
        path.lineTo(9.67, 117.0)
        path.lineTo(9.0, 118.0)
        path.lineTo(8.67, 119.67)
        path.lineTo(6.67, 124.0)
        path.lineTo(6.33, 125.67)
        path.lineTo(4.0, 130.67)
        path.lineTo(3.33, 133.33)
        path.lineTo(0.67, 139.33)
        path.lineTo(0.33, 141.33)
        path.lineTo(0.0, 141.67)
        path.lineTo(0.0, 142.67)
        path.lineTo(0.67, 144.0)
        path.lineTo(20.33, 162.0)
        path.lineTo(23.0, 163.0)
        path.lineTo(142.0, 163.0)
        path.lineTo(142.33, 162.67)
        path.lineTo(144.0, 162.67)
        path.lineTo(151.0, 158.33)
        path.lineTo(152.67, 157.67)
        path.lineTo(155.33, 155.67)
        path.lineTo(156.0, 155.67)
        path.lineTo(157.67, 154.33)
        path.lineTo(166.67, 149.33)
        path.lineTo(168.33, 148.0)
        path.lineTo(169.0, 148.0)
        path.lineTo(170.67, 146.67)
        path.lineTo(176.33, 143.67)
        path.lineTo(178.67, 141.0)
        path.lineTo(178.67, 140.33)
        path.lineTo(182.67, 131.0)
        path.lineTo(183.0, 129.33)
        path.lineTo(184.0, 127.67)
        path.lineTo(184.33, 126.0)
        path.lineTo(188.33, 116.67)
        path.lineTo(189.0, 114.0)
        path.lineTo(194.0, 102.33)
        path.lineTo(194.0, 100.67)
        path.lineTo(177.67, 83.33)
        path.lineTo(176.67, 82.0)
        path.lineTo(176.67, 81.33)
        path.lineTo(177.33, 80.33)
        path.lineTo(178.67, 79.33)
        path.lineTo(180.67, 78.67)
        path.lineTo(182.33, 77.33)
        path.lineTo(183.0, 77.33)
        path.lineTo(190.0, 73.0)
        path.lineTo(193.0, 71.67)
        path.lineTo(196.0, 69.67)
        path.lineTo(196.67, 69.67)
        path.lineTo(198.33, 68.33)
        path.lineTo(204.33, 65.33)
        path.lineTo(205.33, 64.33)
        path.lineTo(206.67, 61.33)
        path.lineTo(207.0, 59.67)
        path.lineTo(209.33, 55.0)
        path.lineTo(209.33, 54.33)
        path.lineTo(210.0, 53.33)
        path.lineTo(212.0, 47.67)
        path.lineTo(212.67, 47.0)
        path.lineTo(214.0, 43.0)
        path.lineTo(216.33, 38.33)
        path.lineTo(216.33, 37.67)
        path.lineTo(217.0, 36.67)
        path.lineTo(217.0, 36.0)
        path.lineTo(217.67, 35.0)
        path.lineTo(219.67, 29.33)
        path.lineTo(222.0, 24.67)
        path.lineTo(222.0, 22.67)
        path.lineTo(221.67, 22.0)
        path.close()
        path.moveTo(135.0, 101.0)
        path.lineTo(133.33, 105.67)
        path.lineTo(130.33, 112.0)
        path.lineTo(129.0, 116.0)
        path.lineTo(126.67, 120.67)
        path.lineTo(126.33, 122.33)
        path.lineTo(125.67, 123.67)
        path.lineTo(124.0, 125.33)
        path.lineTo(122.67, 126.0)
        path.lineTo(67.67, 126.0)
        path.lineTo(66.67, 125.33)
        path.lineTo(66.0, 124.33)
        path.lineTo(66.0, 123.0)
        path.lineTo(66.67, 122.0)
        path.lineTo(67.33, 119.67)
        path.lineTo(69.0, 116.67)
        path.lineTo(69.67, 114.33)
        path.lineTo(71.0, 112.0)
        path.lineTo(71.0, 111.33)
        path.lineTo(72.33, 109.0)
        path.lineTo(72.33, 108.33)
        path.lineTo(73.67, 106.0)
        path.lineTo(73.67, 105.33)
        path.lineTo(75.0, 103.0)
        path.lineTo(75.0, 102.33)
        path.lineTo(76.0, 100.33)
        path.lineTo(77.33, 99.33)
        path.lineTo(96.0, 99.33)
        path.lineTo(96.33, 99.0)
        path.lineTo(133.67, 99.33)
        path.lineTo(135.0, 101.0)
        path.close()
        path.moveTo(91.0, 61.0)
        path.lineTo(91.0, 60.0)
        path.lineTo(92.0, 58.0)
        path.lineTo(92.0, 57.33)
        path.lineTo(93.33, 55.0)
        path.lineTo(93.33, 54.33)
        path.lineTo(94.67, 52.0)
        path.lineTo(94.67, 51.33)
        path.lineTo(96.0, 49.0)
        path.lineTo(96.0, 48.33)
        path.lineTo(99.0, 42.67)
        path.lineTo(99.0, 42.0)
        path.lineTo(99.67, 41.33)
        path.lineTo(100.67, 38.33)
        path.lineTo(103.0, 36.33)
        path.lineTo(155.33, 36.33)
        path.lineTo(156.67, 37.0)
        path.lineTo(157.67, 38.33)
        path.lineTo(157.0, 41.0)
        path.lineTo(154.33, 46.33)
        path.lineTo(153.67, 48.67)
        path.lineTo(152.0, 51.67)
        path.lineTo(152.0, 52.33)
        path.lineTo(149.33, 58.0)
        path.lineTo(149.33, 58.67)
        path.lineTo(148.33, 60.67)
        path.lineTo(146.33, 62.33)
        path.lineTo(145.33, 62.67)
        path.lineTo(92.67, 62.33)
        path.lineTo(91.0, 61.0)
        path.close()
    } else {
        path.moveTo(113.72, 0.0)
        path.lineTo(166.42, 0.0)
        path.quadTo(214.02, 0.0, 200.58, 34.06)
        path.lineTo(163.14, 128.94)
        path.quadTo(149.7, 163.0, 102.1, 163.0)
        path.lineTo(49.4, 163.0)
        path.quadTo(5.2, 163.0, 17.68, 131.37)
        path.lineTo(23.44, 116.78)
        path.lineTo(77.84, 116.78)
        path.lineTo(72.56, 130.16)
        path.lineTo(106.56, 130.16)
        path.lineTo(118.56, 99.75)
        path.lineTo(76.06, 99.75)
        path.quadTo(28.46, 99.75, 41.42, 66.9)
        path.lineTo(54.38, 34.06)
        path.quadTo(67.82, 0.0, 113.72, 0.0)
        path.close()
        path.moveTo(109.26, 32.84)
        path.lineTo(95.82, 66.9)
        path.lineTo(131.52, 66.9)
        path.lineTo(144.96, 32.84)
        path.lineTo(109.26, 32.84)
        path.close()
    }
    canvas.save()
    canvas.clipPath(path: path, evenOdd: true)
    canvas.fillRect(rect: DashRect(x: -5.0, y: 0.0, width: 240.0, height: 164.0), color: sixCream())
    canvas.restore()
}

private func sixIconBadge(canvas: DashCanvas) {
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 30.5, color: rgba(39.0, 37.0, 45.0))
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 27.5, color: rgba(65.0, 65.0, 71.0))
}

private func sixIconAcceleration(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    sixIconBadge(canvas: canvas)
    canvas.drawText(text: "G", x: 32.0, y: 32.0, size: 40.0, weight: DashFontWeight.heavy,
        color: rgba(119.0, 242.0, 217.0), align: DashTextAlign.center)
    canvas.restore()
}

private func sixIconBattery(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    sixIconBadge(canvas: canvas)
    let pink = rgba(243.0, 169.0, 199.0)
    let shell = DashPath()
    shell.addRoundedRect(DashRect(x: 12.0, y: 21.0, width: 37.0, height: 23.0), 4.0)
    canvas.strokePath(path: shell, color: pink, lineWidth: 4.0, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.fillRect(rect: DashRect(x: 49.0, y: 28.0, width: 5.0, height: 9.0), color: pink)
    canvas.fillRect(rect: DashRect(x: 18.0, y: 27.0, width: 22.0, height: 11.0), color: pink)
    canvas.restore()
}

private func sixIconVoltage(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 30.5, color: rgba(39.0, 37.0, 45.0))
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 27.5, color: rgba(65.0, 65.0, 71.0))
    let shape10 = DashPath()
    shape10.addRoundedRect(DashRect(x: 13.0, y: 22.0, width: 36.0, height: 24.0), 4.0)
    canvas.fillPath(path: shape10, color: rgba(255.0, 215.0, 123.0))
    let shape11 = DashPath()
    shape11.addRoundedRect(DashRect(x: 49.0, y: 29.0, width: 4.0, height: 10.0), 1.0)
    canvas.fillPath(path: shape11, color: rgba(255.0, 215.0, 123.0))
    let shape12 = DashPath()
    shape12.moveTo(19.0, 34.0)
    shape12.lineTo(28.0, 34.0)
    shape12.moveTo(23.5, 29.5)
    shape12.lineTo(23.5, 38.5)
    shape12.moveTo(35.0, 34.0)
    shape12.lineTo(43.0, 34.0)
    canvas.strokePath(path: shape12, color: rgba(65.0, 65.0, 71.0), lineWidth: 3.0, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}

private func sixIconRange(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    sixIconBadge(canvas: canvas)
    let green = rgba(145.0, 223.0, 141.0)
    let route = DashPath()
    route.moveTo(14.0, 46.0)
    route.lineTo(25.0, 34.0)
    route.lineTo(33.0, 39.0)
    route.lineTo(49.0, 20.0)
    route.moveTo(37.0, 20.0)
    route.lineTo(49.0, 20.0)
    route.lineTo(49.0, 32.0)
    canvas.strokePath(path: route, color: green, lineWidth: 5.0, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}

private func sixIconPower(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 30.5, color: rgba(39.0, 37.0, 45.0))
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 27.5, color: rgba(65.0, 65.0, 71.0))
    let shape17 = DashPath()
    shape17.moveTo(36.0, 12.0)
    shape17.lineTo(15.0, 36.0)
    shape17.lineTo(29.0, 36.0)
    shape17.lineTo(26.0, 51.0)
    shape17.lineTo(49.0, 27.0)
    shape17.lineTo(34.0, 27.0)
    shape17.lineTo(39.0, 12.0)
    shape17.lineTo(36.0, 12.0)
    shape17.close()
    canvas.fillPath(path: shape17, color: rgba(119.0, 242.0, 217.0))
    canvas.restore()
}

private func sixIconTire(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 30.5, color: rgba(39.0, 37.0, 45.0))
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 27.5, color: rgba(65.0, 65.0, 71.0))
    let shape18 = DashPath()
    shape18.moveTo(19.0, 17.0)
    shape18.quadTo(9.0, 30.0, 13.0, 43.0)
    shape18.quadTo(17.0, 52.0, 32.0, 52.0)
    shape18.quadTo(47.0, 52.0, 51.0, 43.0)
    shape18.quadTo(55.0, 30.0, 45.0, 17.0)
    shape18.lineTo(40.0, 23.0)
    shape18.quadTo(46.0, 32.0, 43.0, 40.0)
    shape18.quadTo(40.0, 44.0, 32.0, 44.0)
    shape18.quadTo(24.0, 44.0, 21.0, 40.0)
    shape18.quadTo(18.0, 32.0, 24.0, 23.0)
    shape18.lineTo(19.0, 17.0)
    shape18.close()
    canvas.fillPath(path: shape18, color: rgba(169.0, 145.0, 237.0))
    let shape19 = DashPath()
    shape19.addRoundedRect(DashRect(x: 29.0, y: 19.0, width: 6.0, height: 15.0), 3.0)
    canvas.fillPath(path: shape19, color: rgba(169.0, 145.0, 237.0))
    canvas.fillCircle(cx: 32.0, cy: 39.0, radius: 3.0, color: rgba(169.0, 145.0, 237.0))
    canvas.restore()
}

private func sixIconTrip(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    sixIconBadge(canvas: canvas)
    let pink = rgba(243.0, 169.0, 199.0)
    let road = DashPath()
    road.moveTo(13.0, 49.0)
    road.lineTo(24.0, 16.0)
    road.moveTo(40.0, 16.0)
    road.lineTo(51.0, 49.0)
    road.moveTo(32.0, 19.0)
    road.lineTo(32.0, 28.0)
    road.moveTo(32.0, 37.0)
    road.lineTo(32.0, 47.0)
    canvas.strokePath(path: road, color: pink, lineWidth: 4.5, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}

private func sixIconClock(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 30.5, color: rgba(39.0, 37.0, 45.0))
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 27.5, color: rgba(65.0, 65.0, 71.0))
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 18.0, color: rgba(255.0, 215.0, 123.0))
    let shape23 = DashPath()
    shape23.moveTo(32.0, 19.0)
    shape23.lineTo(32.0, 32.0)
    shape23.lineTo(41.0, 37.0)
    canvas.strokePath(path: shape23, color: rgba(65.0, 65.0, 71.0), lineWidth: 4.0, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}

private func sixIconLeft(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 30.5, color: rgba(39.0, 37.0, 45.0))
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 27.5, color: rgba(65.0, 65.0, 71.0))
    let shape24 = DashPath()
    shape24.moveTo(48.0, 44.0)
    shape24.lineTo(48.0, 30.0)
    shape24.quadTo(48.0, 23.0, 40.0, 23.0)
    shape24.lineTo(28.0, 23.0)
    shape24.lineTo(28.0, 15.0)
    shape24.lineTo(13.0, 30.0)
    shape24.lineTo(28.0, 45.0)
    shape24.lineTo(28.0, 37.0)
    shape24.lineTo(36.0, 37.0)
    shape24.lineTo(36.0, 44.0)
    shape24.lineTo(48.0, 44.0)
    shape24.close()
    canvas.fillPath(path: shape24, color: rgba(119.0, 242.0, 217.0))
    canvas.restore()
}

private func sixIconRight(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 30.5, color: rgba(39.0, 37.0, 45.0))
    canvas.fillCircle(cx: 32.0, cy: 32.0, radius: 27.5, color: rgba(65.0, 65.0, 71.0))
    let shape25 = DashPath()
    shape25.moveTo(16.0, 44.0)
    shape25.lineTo(16.0, 30.0)
    shape25.quadTo(16.0, 23.0, 24.0, 23.0)
    shape25.lineTo(36.0, 23.0)
    shape25.lineTo(36.0, 15.0)
    shape25.lineTo(51.0, 30.0)
    shape25.lineTo(36.0, 45.0)
    shape25.lineTo(36.0, 37.0)
    shape25.lineTo(28.0, 37.0)
    shape25.lineTo(28.0, 44.0)
    shape25.lineTo(16.0, 44.0)
    shape25.close()
    canvas.fillPath(path: shape25, color: rgba(119.0, 242.0, 217.0))
    canvas.restore()
}

private func sixIconStar(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double, light: Double, pop: Double, opacity: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    let shape26 = DashPath()
    shape26.moveTo(32.0, 5.0)
    shape26.lineTo(40.0, 24.0)
    shape26.lineTo(60.0, 25.0)
    shape26.lineTo(45.0, 39.0)
    shape26.lineTo(50.0, 58.0)
    shape26.lineTo(32.0, 47.0)
    shape26.lineTo(14.0, 58.0)
    shape26.lineTo(19.0, 39.0)
    shape26.lineTo(4.0, 25.0)
    shape26.lineTo(24.0, 24.0)
    shape26.lineTo(32.0, 5.0)
    shape26.close()
    if pop > 0.001 {
        canvas.translate(dx: 32.0, dy: 32.0)
        canvas.scale(sx: 1.0 + pop, sy: 1.0 + pop)
        canvas.translate(dx: -32.0, dy: -32.0)
    }
    let ink = mixColor(rgba(145.0, 135.0, 150.0, 0.67), rgba(218.0, 32.0, 54.0), light)
    canvas.fillPath(path: shape26, color: withAlpha(ink, (0.67 + 0.33 * light) * opacity))
    canvas.strokePath(path: shape26, color: rgba(15.0, 10.0, 16.0, (0.55 + 0.45 * light) * opacity), lineWidth: 3.2 + 0.9 * light,
        cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}

private func sixIconRider(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double, headingDeg: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    let shape27 = DashPath()
    let angle = headingDeg * DASH_PI / 180.0
    let c = dCos(angle)
    let s = dSin(angle)
    let vectorX: [Double] = [0.0, 23.0, 0.0, -23.0]
    let vectorY: [Double] = [-26.0, 23.0, 14.0, 23.0]
    shape27.moveTo(32.0 + 26.0 * s, 32.0 - 26.0 * c)
    for i in 1..<4 {
        let vx = vectorX[i]
        let vy = vectorY[i]
        shape27.lineTo(32.0 + vx * c - vy * s, 32.0 + vx * s + vy * c)
    }
    shape27.close()
    canvas.fillPath(path: shape27, color: rgba(255.0, 255.0, 255.0))
    canvas.strokePath(path: shape27, color: rgba(22.0, 19.0, 28.0), lineWidth: 4.0, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}

private func sixIconDestination(canvas: DashCanvas, x: Double, y: Double, size: Double, iconAspect: Double) {
    canvas.save()
    sixIconTransform(canvas: canvas, x: x, y: y, size: size, iconAspect: iconAspect)
    let shape28 = DashPath()
    shape28.moveTo(32.0, 8.0)
    shape28.lineTo(55.0, 32.0)
    shape28.lineTo(32.0, 56.0)
    shape28.lineTo(9.0, 32.0)
    shape28.lineTo(32.0, 8.0)
    shape28.close()
    canvas.fillPath(path: shape28, color: rgba(255.0, 215.0, 123.0))
    canvas.strokePath(path: shape28, color: rgba(39.0, 37.0, 45.0), lineWidth: 4.0, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    canvas.restore()
}
