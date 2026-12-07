"
SGDStepFunctionNeuralNetworkMachineLearningRudesheim is plain stochastic gradient descent as a StepFunction: the updated value is x - ( learningRate * d ), x being the current parameter and d its gradient. It holds no state between steps (momentum and Adam need a state-carrying StepFunction, which is not implemented yet -- see the design note opencl-step-function-design in NocoDB).

The learning rate is a value of the StepFunction, not part of its identity: changing it never changes the generated OpenCL kernel (it is passed as a kernel argument), so the compiled program is reused.
"
Class {
	#name : 'SGDStepFunctionNeuralNetworkMachineLearningRudesheim',
	#superclass : 'Object',
	#traits : 'TStepFunctionNeuralNetworkMachineLearningRudesheim + TShouldntNewRudesheim',
	#classTraits : 'TStepFunctionNeuralNetworkMachineLearningRudesheim classTrait + TShouldntNewRudesheim classTrait',
	#instVars : [
		'learningRate'
	],
	#category : 'Rudesheim-NeuralNetwork-Private',
	#package : 'Rudesheim-NeuralNetwork-Private'
}

{ #category : 'instance creation' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheim class >> learningRate: aRateFloat [
	^ super new
		setLearningRate:	aRateFloat;
		yourself.
]

{ #category : 'accessing' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheim >> learningRate [
	^ learningRate.
]

{ #category : 'initialization' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheim >> setLearningRate: aRateFloat [
	learningRate := aRateFloat.
]

{ #category : 'evaluating' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheim >> valueFrom: aWeightNumber
gradient: aGradientNumber [
	^ aWeightNumber - ( self learningRate * aGradientNumber ).
]
