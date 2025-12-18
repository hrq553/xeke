interface ButtonItem {
  label: string;
  color: string;
  span: number;
  bgColor?: string;
}

@Entry
@Component
struct CalculatorApp {
  @State inputStr: string = '0';
  @State resultStr: string = '0';

  private buttonRows: ButtonItem[][] = [
    [
      { label: 'C', color: '#FFFFFF', bgColor: 'red', span: 2 },
      { label: '←', color: '#FFFFFF', bgColor: 'blue', span: 1 },
      { label: '÷', color: '#FFFFFF', bgColor: '#4a5568', span: 1 }
    ],
    [
      { label: '7', color: '#333333', span: 1 },
      { label: '8', color: '#333333', span: 1 },
      { label: '9', color: '#333333', span: 1 },
      { label: '×', color: '#FFFFFF', bgColor: '#4a5568', span: 1 }
    ],
    [
      { label: '4', color: '#333333', span: 1 },
      { label: '5', color: '#333333', span: 1 },
      { label: '6', color: '#333333', span: 1 },
      { label: '-', color: '#FFFFFF', bgColor: '#4a5568', span: 1 }
    ],
    [
      { label: '1', color: '#333333', span: 1 },
      { label: '2', color: '#333333', span: 1 },
      { label: '3', color: '#333333', span: 1 },
      { label: '+', color: '#FFFFFF', bgColor: '#4a5568', span: 1 }
    ],
    [
      { label: '0', color: '#333333', span: 2 },
      { label: '.', color: '#333333', span: 1 },
      { label: '=', color: '#FFFFFF', bgColor: '#4a5568', span: 1 }
    ]
  ];

  build() {
    Column() {
      Column() {
        Text(this.inputStr)
          .fontSize(24)
          .textAlign(TextAlign.End)
          .padding({ left: 24, right: 24, top: 24 })
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontColor('#666666');

        Text(this.resultStr)
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.End)
          .padding({ left: 24, right: 24, bottom: 24, top: 8 })
          .width('100%')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontColor('#333333');
      }
      .width('100%')
      .height('30%')
      .justifyContent(FlexAlign.End)
      .backgroundColor('#f8f9fa')

      Column() {
        ForEach(this.buttonRows, (row: ButtonItem[], rowIndex: number) => {
          Row() {
            ForEach(row, (btn: ButtonItem, colIndex: number) => {
              Button(btn.label)
                .width(btn.span === 2 ? '50%' : '25%')
                .height('100%')
                .fontSize(28)
                .fontWeight(FontWeight.Medium)
                .backgroundColor(btn.bgColor || '#f1f5f9')
                .fontColor(btn.color)
                .borderRadius(12)
                .margin(4)
                .onClick(() => this.handleButtonClick(btn.label))
            })
          }
          .width('100%')
          .height('20%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ top: rowIndex === 0 ? 0 : 8 })
        })
      }
      .width('100%')
      .height('70%')
      .padding(16)
      .backgroundColor('#ffffff')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#ffffff')
  }

  private handleButtonClick(label: string): void {
    const operators: string[] = ['+', '-', '×', '÷'];

    if (label === 'C') {
      this.inputStr = '0';
      this.resultStr = '0';
      return;
    }

    if (label === '←') {
      if (this.inputStr.length > 1) {
        this.inputStr = this.inputStr.slice(0, -1);
      } else {
        this.inputStr = '0';
      }
      this.evaluateExpression();
      return;
    }

    if (label === '=') {
      if (this.inputStr !== '0') {
        this.inputStr = this.resultStr;
      }
      return;
    }

    if (this.inputStr === '0' && !operators.includes(label) && label !== '.') {
      this.inputStr = label;
    } else {
      const lastChar: string = this.inputStr.slice(-1);
      const operatorChars: string[] = ['+', '-', '×', '÷', '.'];

      if (operatorChars.includes(lastChar) && operatorChars.includes(label)) {
        this.inputStr = this.inputStr.slice(0, -1) + label;
      } else {
        this.inputStr += label;
      }
    }

    this.evaluateExpression();
  }

  private evaluateExpression(): void {
    try {
      if (this.inputStr === '0') {
        this.resultStr = '0';
        return;
      }

      let expression: string = this.inputStr
        .replace(/×/g, '*')
        .replace(/÷/g, '/');

      if (/[+\-*/.]$/.test(expression)) {
        expression = expression.slice(0, -1);
      }

      if (expression === '') {
        this.resultStr = '0';
        return;
      }

      const result: number = this.safeCalculate(expression);

      if (isNaN(result) || !isFinite(result)) {
        this.resultStr = '错误';
      } else {
        this.resultStr = this.formatResult(result);
      }
    } catch {
      this.resultStr = '错误';
    }
  }

  private safeCalculate(expression: string): number {
    // 使用基于栈的简单表达式计算
    const tokens: string[] = this.tokenize(expression);
    const values: number[] = [];
    const ops: string[] = [];

    const precedence: Record<string, number> = {
      '+': 1,
      '-': 1,
      '*': 2,
      '/': 2
    };

    const applyOp = (op: string, b: number, a: number): number => {
      switch (op) {
        case '+': return a + b;
        case '-': return a - b;
        case '*': return a * b;
        case '/':
          if (b === 0) throw new Error('除零错误');
          return a / b;
        default: throw new Error('未知运算符');
      }
    };

    for (const token of tokens) {
      if (!isNaN(Number(token))) {
        values.push(Number(token));
      } else if (token === '(') {
        ops.push(token);
      } else if (token === ')') {
        while (ops.length > 0 && ops[ops.length - 1] !== '(') {
          const op: string = ops.pop()!;
          const b: number = values.pop()!;
          const a: number = values.pop()!;
          values.push(applyOp(op, b, a));
        }
        ops.pop(); // 移除 '('
      } else if (['+', '-', '*', '/'].includes(token)) {
        while (ops.length > 0 &&
          ops[ops.length - 1] !== '(' &&
          precedence[ops[ops.length - 1]] >= precedence[token]) {
          const op: string = ops.pop()!;
          const b: number = values.pop()!;
          const a: number = values.pop()!;
          values.push(applyOp(op, b, a));
        }
        ops.push(token);
      }
    }

    while (ops.length > 0) {
      const op: string = ops.pop()!;
      const b: number = values.pop()!;
      const a: number = values.pop()!;
      values.push(applyOp(op, b, a));
    }

    return values[0];
  }

  private tokenize(expression: string): string[] {
    const tokens: string[] = [];
    let current = '';

    for (let i = 0; i < expression.length; i++) {
      const char = expression[i];

      if (['+', '-', '*', '/', '(', ')'].includes(char)) {
        if (current !== '') {
          tokens.push(current);
          current = '';
        }
        tokens.push(char);
      } else if (char === ' ') {
        if (current !== '') {
          tokens.push(current);
          current = '';
        }
      } else {
        current += char;
      }
    }

    if (current !== '') {
      tokens.push(current);
    }

    return tokens;
  }

  private formatResult(value: number): string {
    if (value % 1 === 0) {
      return value.toString();
    }

    let formatted: string = value.toFixed(6);
    formatted = formatted.replace(/(\.\d*?[1-9])0+$/, '$1').replace(/\.0*$/, '');

    if (formatted.length > 12) {
      return value.toExponential(4);
    }

    return formatted;
  }
}