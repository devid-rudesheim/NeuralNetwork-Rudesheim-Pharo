Class {
	#name : 'StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheimTest',
	#superclass : 'TestCase',
	#category : 'Rudesheim-NeuralNetwork-OpenCL-Tests-StepFunction',
	#package : 'Rudesheim-NeuralNetwork-OpenCL-Tests',
	#tag : 'StepFunction'
}

{ #category : 'accessing' }
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheimTest >> generatedSource [
	"The source of a StepKernelSource... is a class-side utility (no instances), so this
	is a plain TestCase rather than a BasicRudesheimTest."
	^ StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheim
		sourceFor:
		(
			Rudesheim MachineLearning NeuralNetwork StepFunction SGD
				learningRate:	0.1
		).
]

{ #category : 'tests' }
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheimTest >> testNewBufferSteppedByMatchesHostEvaluation [
	|
		cl
		stepFunction
		weights
		gradients
		weightsBuffer
		gradientsBuffer
		steppedBuffer
		stepped
	|

	cl := Rudesheim MachineLearning NeuralNetwork OpenCL.

	stepFunction :=
		Rudesheim MachineLearning NeuralNetwork StepFunction SGD
			learningRate:	0.25.

	weights := #( 1.0 -2.0 0.5 3.0 ).
	gradients := #( 0.4 0.2 -1.0 0.0 ).

	weightsBuffer :=
		cl context
			newCLBufferWith:	weights
			elementType:	TFBasicType float.

	gradientsBuffer :=
		cl context
			newCLBufferWith:	gradients
			elementType:	TFBasicType float.

	steppedBuffer :=
		cl
			newBufferSteppedBy:	stepFunction
			weights:	weightsBuffer
			gradients:	gradientsBuffer
			count:	weights size.
	[
		stepped :=
			cl commandQueue
				readFrom:	steppedBuffer
				count:	weights size
				elementType:	TFBasicType float.
	]
		ensure:
		[
			weightsBuffer release.
			gradientsBuffer release.
			steppedBuffer release.
		].

	(
		stepFunction
			valueFrom:	weights
			gradient:	gradients
	)
		with:	stepped
		do:
		[ :expected :actual |
			self
				assert:	actual
				closeTo:	expected
				precision:	0.0001.
		].
]

{ #category : 'tests' }
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheimTest >> testSourceDeclaresKernelWithStepFunctionName [
	self
		assert:
		(
			self generatedSource
				includesSubstring:	'kernel void ApplySgdStep'
		).
]

{ #category : 'tests' }
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheimTest >> testSourceDeclaresStepArgumentsAfterCount [
	self
		assert:
		(
			self generatedSource
				includesSubstring:	'uint count, float eta'
		).
]

{ #category : 'tests' }
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheimTest >> testSourceDoesNotContainLearningRateValue [
	"The value goes in as a kernel argument; baking it into the source would
	force a recompilation for every learning rate."
	self
		deny:
		(
			self generatedSource
				includesSubstring:	'0.1'
		).
]

{ #category : 'tests' }
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheimTest >> testSourceEmbedsExpressionInSkeleton [
	self
		assert:
		(
			self generatedSource
				includesSubstring:	'out[i] = x - ( eta * d );'
		).
]
