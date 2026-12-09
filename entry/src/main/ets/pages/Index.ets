import { Student } from '../model/Student';
import { RDB } from '../RDB/rdb';

@Entry
@Component
struct Index {
  private rdb?: RDB
  @State loading: boolean = false
  @State students: Student[] = []
  @State angle: number = 0

  aboutToAppear() {
    this.rdb = new RDB(this.getUIContext().getHostContext()!)
    this.getData(0)
  }

  build() {
    Column() {
      if (this.loading) {
        Progress({ value: 30, total: 100, type: ProgressType.Ring })
          .size({ width: '100px', height: '100px' })
          .color(Color.White)
          .style({ enableSmoothEffect: false })
          .rotate({ angle: this.angle })
          .animation({ duration: 500, curve: Curve.Linear, iterations: -1 })
          .onAppear(() => {
            this.angle = 360;
          })
          .onDisAppear(() => {
            this.angle = 0;
          })
      } else if (this.students.length === 0) {
        Text('No Students').fontColor(Color.White)
      } else {
        List() {
          // Empty item to fill top space
          ListItem().width('100%').height('17%')

          ForEach(this.students, (student: Student) => {
            ListItem() {
              Column() {
                Text(student.name).fontColor(Color.White)
              }.backgroundColor(Color.Grey).borderRadius('16px').padding(16).width('100%')
            }.margin({ top: 16 }).width('100%')
          })

          // Empty item to fill bottom space
          ListItem().width('100%').height('25%')
        }.width('85%').height('100%').scrollBar(BarState.Off)
        .onReachEnd(() => {
          if (this.students.length !== 0) {
            this.getData(this.students.length)
          }
        })
      }
    }.width('100%').height('100%')
  }

  async getData(offset: number) {
    this.loading = true
    const chunk = await this.rdb?.getData(offset) ?? []
    const foo = [...this.students, ...chunk]
    this.students = foo
    this.loading = false
  }
}