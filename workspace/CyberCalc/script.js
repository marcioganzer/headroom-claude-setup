const display = document.getElementById('display');
const equalBtn = document.getElementById('equal');
const clearBtn = document.getElementById('clear');
const keys = document.querySelectorAll('.key');

let currentInput = '';
let operator = '';
let firstOperand = null;

function updateDisplay(val) {
  display.textContent = val;
}

function appendToInput(val) {
  currentInput += val;
  updateDisplay(currentInput || '0');
}

function handleOperator(op) {
  if (currentInput === '') return;
  if (firstOperand === null) {
    firstOperand = parseFloat(currentInput);
  } else if (operator) {
    firstOperand = compute(firstOperand, operator, parseFloat(currentInput));
    updateDisplay(firstOperand);
  }
  operator = op;
  currentInput = '';
}

function compute(a, op, b) {
  switch (op) {
    case '+': return a + b;
    case '-': return a - b;
    case '*': return a * b;
    case '/': return b === 0 ? 'Erro' : a / b;
    default: return b;
  }
}

function computeResult() {
  if (operator && currentInput !== '') {
    const result = compute(firstOperand, operator, parseFloat(currentInput));
    updateDisplay(result);
    // reset for next calculation
    currentInput = result.toString();
    operator = '';
    firstOperand = null;
  }
}

function clearAll() {
  currentInput = '';
  operator = '';
  firstOperand = null;
  updateDisplay('0');
}

// event listeners
keys.forEach(btn => {
  btn.addEventListener('click', () => {
    const val = btn.dataset.value;
    const op = btn.dataset.op;
    if (val !== undefined) {
      appendToInput(val);
    } else if (op) {
      handleOperator(op);
    }
  });
});

equalBtn.addEventListener('click', computeResult);
clearBtn.addEventListener('click', clearAll);