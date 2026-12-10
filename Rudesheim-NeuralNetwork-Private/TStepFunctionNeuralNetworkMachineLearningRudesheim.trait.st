Trait {
	#name : 'TStepFunctionNeuralNetworkMachineLearningRudesheim',
	#category : 'Rudesheim-NeuralNetwork-Private',
	#package : 'Rudesheim-NeuralNetwork-Private'
}

{ #category : 'evaluating' }
TStepFunctionNeuralNetworkMachineLearningRudesheim >> valueFrom: aWeightNumber
gradient: aGradientNumber [
	"Answers the updated value for one parameter: x - step( x, d ) where x is
	aWeightNumber and d is aGradientNumber. Both arguments may also be
	equally-sized collections (Pharo broadcasts the arithmetic), which is how the
	Pure (host-side) layers apply a step to a whole row of weights at once.

	This is the host-side (Smalltalk) evaluation. A StepFunction used with the
	OpenCL backend additionally answers kernelName / expression / arguments
	(see the Rudesheim-NeuralNetwork-OpenCL-Private package), which describe the
	same formula in OpenCL C. The two are written by hand and must agree; the
	CPU/GPU numeric-match tests guard that."
	^ self subclassResponsibility.
]
