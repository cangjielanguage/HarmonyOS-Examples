/*
 *
 *   Copyright (c) 2025 Huawei Device Co., Ltd.
 *   Licensed under the Apache License, Version 2.0 (the "License");
 *   you may not use this file except in compliance with the License.
 *   You may obtain a copy of the License at
 *
 *       http://www.apache.org/licenses/LICENSE-2.0
 *
 *   Unless required by applicable law or agreed to in writing, software
 *   distributed under the License is distributed on an "AS IS" BASIS,
 *   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *   See the License for the specific language governing permissions and
 *   limitations under the License.
 *
 */

import { TABINFO } from '../model/TabBarData';
import { TabBarDataType } from '../model/DataType';

@Entry
@Component
struct MainPage {
  @Provide('NavPathStack') pathStack: NavPathStack = new NavPathStack()
  @StorageProp('bottomRectHeight') bottomRectHeight: number = 0;
  @StorageProp('topRectHeight') topRectHeight: number = 0;
  @State startDate: string = '';
  @State endDate: string = '';

  build() {
    Navigation(this.pathStack) {
      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          Column() {
            this.titleBuilder()
            this.roomDetail()
            this.roomReservation()
          }
          .height('100%')
          .safeAreaPadding({ top: px2vp(this.topRectHeight) })
        }
      }
      .barHeight(0)
      .layoutWeight(1)

      this.tabBuilder()
    }
    .height('100%')
    .hideToolBar(true)
    .backgroundColor($r('app.color.background'))

  }

  @Builder
  titleBuilder() {
    Column() {
      Text($r('app.string.room_detail'))
        .fontWeight(500)
        .fontSize(18)
        .margin({ top: 5 })
      Image($r('app.media.room'))
        .width(350)
        .height(155)
        .margin({ top: 20 })
    }
  }

  // 房间详情
  @Builder
  roomDetail() {
    Column() {
      Text($r('app.string.room_description'))
        .fontSize(18)
        .fontWeight(700)
        .margin({ top: 16, left: 7 })
      Text($r('app.string.location'))
        .fontSize(12)
        .fontWeight(400)
        .opacity(0.4)
        .margin({ top: 14, left: 7 })
      Text($r('app.string.price'))
        .fontSize(24)
        .fontWeight(700)
        .fontColor($r('app.color.price_font_color'))
        .margin({ top: 14, left: 7 })
    }
    .margin({ top: 12 })
    .alignItems(HorizontalAlign.Start)
    .width(350)
    .height(122)
    .borderRadius(16)
    .backgroundColor(Color.White)
  }

  // 房间预订
  @Builder
  roomReservation() {
    Column() {
      Row() {
        Image($r('app.media.house'))
          .width(18)
          .height(18)
        Text($r('app.string.room_description1'))
          .fontWeight(400)
          .fontSize(14)
          .margin({ left: 6 })
      }
      .margin({ top: 14, left: 7 })

      Row() {
        Text($r('app.string.room_name'))
          .fontWeight(500)
          .fontSize(16)
        Text($r('app.string.price'))
          .fontWeight(700)
          .fontSize(20)
          .margin({ left: 200 })
      }
      .margin({ top: 14, left: 7 })

      Column() {
        Row() {
          Text($r('app.string.check_in_data'))
            .fontWeight(400)
            .fontSize(12)
            .opacity(0.5)
            .margin({ left: 7 })
          Text($r('app.string.check_out_data'))
            .fontWeight(400)
            .fontSize(12)
            .opacity(0.5)
            .margin({ left: 220 })
        }
        .margin({ top: 10 })
        .width('100%')

        Row() {
          Text(this.startDate)
            .fontWeight(500)
            .fontSize(16)
            .margin({ left: 8 })
            .width(100)
          Text(this.endDate)
            .fontWeight(500)
            .fontSize(16)
            .margin({ left: 130 })
            .width(100)
        }
        .margin({ top: 10 })
        .width('100%')

      }

    }
    .onClick(() => {
      this.pathStack.pushPathByName('calendarPage', null, (info: PopInfo) => {
        let date = info.result as string[];
        this.startDate = date[0];
        this.endDate = date[1];
      })
    })
    .margin({ top: 12 })
    .alignItems(HorizontalAlign.Start)
    .width(350)
    .height(150)
    .borderRadius(16)
    .backgroundColor(Color.White)

  }

  @Builder
  tabBuilder() {
    Flex({ justifyContent: FlexAlign.SpaceAround, alignItems: ItemAlign.Center }) {
      ForEach(TABINFO, (item: TabBarDataType, index: number) => {
        Column() {
          Image(TABINFO[index].icon)
            .width(21)
            .height(21)
            .margin({ top: 5 })
          Text(TABINFO[index].title)
            .fontSize(10)
            .fontWeight(500)
            .opacity(0.6)
        }
      })
    }
    .safeAreaPadding({ bottom: px2vp(this.bottomRectHeight) })
    .height(70)
    .backgroundColor(Color.White)
  }
}