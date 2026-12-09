import { ColorMetrics, LengthMetrics, SegmentButtonV2ItemOptions, SegmentButtonV2Items, TabSegmentButtonV2,
  uiMaterial } from '@kit.ArkUI'
import { deviceInfo } from '@kit.BasicServicesKit'
import { ThemeConstants } from '../theme/ThemeConstants'
import { SegmentButtonTheme } from '../theme/SegmentButtonTheme'

/**
 * Shared segmented control for NextE switchers. It owns the approved Koma style layer only:
 * settled selection fill, brand selected label, native tokens elsewhere, theme re-resolution and,
 * in immersive title slots, the native immersive material with interactive touch highlight.
 * Geometry stays with each call site: height, padding, item padding and font size are parameters
 * that default to "not set", so existing sheets and bars keep their original metrics.
 */
@ComponentV2
export struct NextESegmentedControl {
  @Param labels: string[] = []
  @Param selectedIndex: number = 0
  @Param effectiveDark: boolean = false
  @Param immersiveTitle: boolean = false
  @Param controlWidth: number | ResourceStr = '100%'
  /** 0 keeps the native intrinsic height; otherwise the node never shrinks below it. */
  @Param minHeight: number = 0
  /** Uniform outer padding of the segment node; 0 keeps the original no-padding layout. */
  @Param outerPadding: number = 0
  @Param itemFontSize: number | undefined = undefined
  @Param itemPaddingV: number | undefined = undefined
  @Param itemPaddingH: number | undefined = undefined
  @Event select: (index: number) => void = (_index: number) => {}

  @Computed
  private get titleMaterial(): uiMaterial.Material | undefined {
    if (!this.immersiveTitle) return undefined
    if (deviceInfo.apiAvailable('26.0.0')) {
      if (uiMaterial.isImmersiveMaterialSupported()) {
        return new uiMaterial.ImmersiveMaterial({
          style: uiMaterial.ImmersiveStyle.ULTRA_THIN,
          colorInvert: true,
          interactive: true,
          lightEffect: { color: $r('sys.color.interactive_click') },
        })
      }
    }
    return undefined
  }

  private items(): SegmentButtonV2Items {
    const itemOptions: SegmentButtonV2ItemOptions[] = []
    this.labels.forEach((label: string): void => {
      const item: SegmentButtonV2ItemOptions = { text: label }
      itemOptions.push(item)
    })
    return new SegmentButtonV2Items(itemOptions)
  }

  build() {
    TabSegmentButtonV2({
      items: this.items(),
      selectedIndex: this.selectedIndex,
      // The material already settles the drag. Use the system's default selection animation there.
      enableStateAnimation: this.titleMaterial === undefined,
      itemFontSize: this.itemFontSize === undefined ? undefined : LengthMetrics.vp(this.itemFontSize),
      itemSelectedFontSize: this.itemFontSize === undefined ? undefined : LengthMetrics.vp(this.itemFontSize),
      itemFontWeight: FontWeight.Medium,
      itemSelectedFontWeight: FontWeight.Medium,
      itemFontColor: SegmentButtonTheme.itemFont(this.effectiveDark),
      itemSelectedFontColor: ColorMetrics.resourceColor(ThemeConstants.BRAND_PRIMARY),
      buttonBackgroundColor: SegmentButtonTheme.tabButtonBackground(this.effectiveDark),
      itemSelectedBackgroundColor: nexteSegmentSelectedBackground(this.effectiveDark),
      itemPadding: this.itemPaddingV === undefined || this.itemPaddingH === undefined ? undefined : {
        top: LengthMetrics.vp(this.itemPaddingV),
        bottom: LengthMetrics.vp(this.itemPaddingV),
        start: LengthMetrics.vp(this.itemPaddingH),
        end: LengthMetrics.vp(this.itemPaddingH),
      },
      // Selection changes cover both taps and completed native drags. Existing
      // callers still receive their original tap callback, including reselects.
      $selectedIndex: this.immersiveTitle ? (index: number): void => { this.select(index) } : undefined,
      onItemClicked: this.immersiveTitle ? undefined : (index: number): void => { this.select(index) },
      backgroundSystemMaterial: this.titleMaterial,
    })
      .width(this.controlWidth)
      .constraintSize({ minHeight: this.minHeight })
      .padding(this.outerPadding)
  }
}

/** Settled selection contrast (Koma): a soft fill under the label instead of the native solid token. */
export function nexteSegmentSelectedBackground(effectiveDark: boolean): ColorMetrics {
  return effectiveDark ? ColorMetrics.rgba(255, 255, 255, 31 / 255) : ColorMetrics.rgba(0, 0, 0, 31 / 255)
}
